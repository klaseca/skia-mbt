///|
fn library_paths(host : @artifacts.Host) -> Array[String] {
  let release = @path.Path("out") /
    @path.Path(host.os) /
    @path.Path(host.library_arch()) /
    "release"
  let libraries = match host.os {
    "windows" => ["libSkiaSharp.lib", "libSkiaSharp.dll"]
    "linux" => ["libSkiaSharp.so"]
    _ => ["libSkiaSharp.dylib"]
  }
  libraries.map(file => (release / @path.Path(file)).to_string())
}

///|
fn sdk_layout(libraries : Array[String]) -> @artifacts.Layout {
  {
    required: libraries,
    export_files: Some([libraries[libraries.length() - 1]]),
  }
}

///|
/// Build the pinned SkiaSharp SDK and select it for the current Moon project.
pub async fn prepare(
  target_dir? : String,
  refresh~ : Bool = false,
  offline~ : Bool = false,
) -> @artifacts.Artifact {
  guard !(refresh && offline) else {
    fail(
      "Refreshing Skia requires network access. Remove --offline or --refresh.",
    )
  }
  let host = @artifacts.host()
  let target_dir = target_dir.map(dir => @path.Path(dir))
  let store = @artifacts.project_store(
    "skia",
    target_dir?,
    selection=(host, SKIA_REVISION),
    offline~,
  )
  let libraries = library_paths(host)
  let install = if refresh {
    @artifacts.Store::refresh_build
  } else {
    @artifacts.Store::install_build
  }
  install(store, recipe(host), sdk_layout(libraries), async fn(
    work,
    output,
    _,
  ) {
    guard !store.offline else {
      fail(
        "Offline: no cached Skia installation matches the current build settings",
      )
    }
    build(work, host.os == "windows")
    install_output(work / "skia", output, libraries)
  })
}

///|
/// Restore the selected SDK without fetching or building Skia.
pub async fn reinstall(target_dir? : String) -> @artifacts.Artifact {
  let host = @artifacts.host()
  let target_dir = target_dir.map(dir => @path.Path(dir))
  let store = @artifacts.project_store(
    "skia",
    target_dir?,
    selection=(host, SKIA_REVISION),
  )
  let libraries = library_paths(host)
  let (store, selected) = store.for_reinstall()
  let key = match selected {
    Some(key) => key
    None => @artifacts.cache_key(recipe(host))
  }
  store.reinstall_build(key, sdk_layout(libraries), async fn(work, output) {
    let marker = work / "dependencies-ready"
    guard @fs.exists(marker.to_string()) &&
      @fs.read_text(marker.to_string()) == SKIA_REVISION else {
      fail("No matching local Skia build. Run setup with --refresh.")
    }
    install_output(work / "skia", output, libraries)
  })
}

///|
fn recipe(host : @artifacts.Host) -> Json {
  let tools : Map[String, String] = Map([])
  let variables = match host.os {
    "windows" =>
      [
        "CLANG_WIN", "VCINSTALLDIR", "VSINSTALLDIR", "VCToolsInstallDir", "VSCMD_VER",
      ]
    "macos" => ["CC", "CXX", "SDKROOT", "MACOSX_DEPLOYMENT_TARGET"]
    _ => ["CC", "CXX"]
  }
  variables.push("DEPOT_TOOLS")
  for name in variables {
    tools[name] = @env.get_env_var(name).unwrap_or("")
  }
  {
    "revision": SKIA_REVISION,
    "target": host.target,
    "build_script": @artifacts.cache_key(Json::string(build_script)),
    "d3d12_source": @artifacts.cache_key(Json::string(d3d12_source)),
    "toolchain": @json.to_json(tools),
  }
}

///|
/// Export the Skia runtime selected for this project by setup.
pub async fn export_selected_runtime(
  destination : String,
  target_dir? : String,
) -> Unit {
  let host = @artifacts.host()
  let target_dir = target_dir.map(dir => @path.Path(dir))
  let store = @artifacts.project_store("skia", target_dir?)
  let name = "SKIA_PATH"
  let override_path = match @env.get_env_var(name) {
    None | Some("") => None
    Some(path) => Some((name, path))
  }
  let sdk = store.selected(host, SKIA_REVISION, override_path?)
  sdk.export_to(@path.Path(destination))
}
