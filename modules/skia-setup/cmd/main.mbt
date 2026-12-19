///|
async fn main {
  let flags = [
    @argparse.FlagArg(
      "reinstall",
      about="Restore from local cache without downloading or compiling",
    ),
    @argparse.FlagArg("refresh", about="Rebuild from a fresh checkout"),
    @argparse.FlagArg(
      "offline",
      about="Reuse a cached Skia installation matching the current build settings",
    ),
  ]
  let options = [
    @argparse.OptionArg("target-dir", about="Moon build directory"),
    @argparse.OptionArg(
      "stage",
      about="Export the selected Skia runtime to this directory",
    ),
  ]
  match
    @argparse.Command("skia-setup", flags~, options~).parse_outcome(
      argv=@env.args()[1:],
    ) {
    Help(text) | Version(text) => println(text)
    Failed(error) => {
      println(error.to_string())
      @env.exit(2)
    }
    Parsed(args) => {
      let reinstall = args.flags.get("reinstall") == Some(true)
      let refresh = args.flags.get("refresh") == Some(true)
      if reinstall && refresh {
        println("Choose either --reinstall or --refresh")
        @env.exit(2)
      }
      let target_dir = args.values
        .get("target-dir")
        .bind(values => values.get(0))
      if args.values.get("stage") is Some([destination, ..]) {
        if reinstall || refresh {
          println(
            "--stage exports an existing installation. Run setup separately.",
          )
          @env.exit(2)
        }
        @setup.export_selected_runtime(destination, target_dir?)
        println("Skia runtime exported to \{destination}")
      } else {
        let sdk = if reinstall {
          @setup.reinstall(target_dir?)
        } else {
          @setup.prepare(
            target_dir?,
            refresh~,
            offline=args.flags.get("offline") == Some(true),
          )
        }
        println("Skia ready at \{sdk.root}")
      }
    }
  }
}
