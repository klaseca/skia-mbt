///|
async fn checkout_skia(root : @path.Path) -> Unit {
  @fs.mkdir(root.to_string(), recursive=true, allow_existing=true)
  if !@fs.exists((root / ".git").to_string()) {
    ignore(
      @process.run("git", ["init", "--quiet"], cwd=root.to_string(), accepted_exit_code=code => {
        code == 0
      }),
    )
  }
  let head = @process.run(
    "git",
    ["rev-parse", "--verify", "HEAD"],
    cwd=root.to_string(),
    stdout=Collect,
    stderr=Discard,
    accepted_exit_code=_ => true,
  )
  if head.exit_code == 0 && head.stdout_text().trim() == SKIA_REVISION {
    return
  }
  ignore(
    @process.run(
      "git",
      [
        "fetch",
        "--depth=1",
        "--no-tags",
        "https://github.com/mono/skia.git",
        SKIA_REVISION,
      ],
      cwd=root.to_string(),
      stdout=Inherit,
      stderr=Inherit,
      accepted_exit_code=code => code == 0,
    ),
  )
  ignore(
    @process.run(
      "git",
      [
        "-c",
        "core.longpaths=true",
        "checkout",
        "--quiet",
        "--detach",
        SKIA_REVISION,
      ],
      cwd=root.to_string(),
      stderr=Inherit,
      accepted_exit_code=code => code == 0,
    ),
  )
}

///|
async fn copy_headers(source : @path.Path, destination : @path.Path) -> Unit {
  @fs.mkdir(destination.to_string(), recursive=true, allow_existing=true)
  for entry in @fs.readdir(source.to_string()) {
    let input = source / @path.Path(entry)
    let output = destination / @path.Path(entry)
    if @fs.kind(input.to_string()) is Directory {
      copy_headers(input, output)
    } else {
      @artifacts.copy_file(input, output)
    }
  }
}

///|
async fn build(work : @path.Path, windows : Bool) -> Unit {
  let source = work / "skia"
  checkout_skia(source)
  let support = work / "build-support"
  @fs.mkdir(support.to_string(), recursive=true, allow_existing=true)
  @fs.write_text((support / "build_skia.py").to_string(), build_script)
  @fs.write_text((support / "skia_d3d12.cpp").to_string(), d3d12_source)
  let synced = work / "dependencies-ready"
  let args = ["build_skia.py", "--skia-dir", source.to_string()]
  if @fs.exists(synced.to_string()) {
    args.push("--skip-deps")
  }
  if windows {
    args.push("--d3d12")
  }
  let python = if windows { "python" } else { "python3" }
  ignore(
    @process.run(
      python,
      args,
      cwd=support.to_string(),
      stdout=Inherit,
      stderr=Inherit,
      accepted_exit_code=code => code == 0,
    ),
  )
  @fs.write_text(synced.to_string(), SKIA_REVISION)
}

///|
async fn install_output(
  source : @path.Path,
  destination : @path.Path,
  libraries : Array[String],
) -> Unit {
  copy_headers(source / "include", destination / "include")
  for file in libraries {
    let file = @path.Path(file)
    @artifacts.copy_file(source / file, destination / file)
  }
}
