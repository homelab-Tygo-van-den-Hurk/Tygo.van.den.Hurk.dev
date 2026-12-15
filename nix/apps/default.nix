{
  perSystem =
    {
      config,
      self',
      pkgs,
      ...
    }:
    {
      apps.default = config.apps.dev;

      # NPM compatibility

      apps.dev = with pkgs; rec {
        type = "app";
        meta.description = "Run the astro development server.";
        program = writeShellApplication {
          inherit meta;
          name = "dev";
          runtimeInputs = with self'.packages; [ nodejs ];
          text = ''
            ROOT="$(git rev-parse --show-toplevel)"
            [ -d "$ROOT/node_modules" ] || npm ci
            exec npm run dev -- "$@"
          '';
        };
      };

      apps.host = with pkgs; rec {
        type = "app";
        meta.description = "Run the astro development server exposed to all interfaces.";
        program = writeShellApplication {
          inherit meta;
          name = "host";
          runtimeInputs = with self'.packages; [ nodejs ];
          text = ''
            ROOT="$(git rev-parse --show-toplevel)"
            [ -d "$ROOT/node_modules" ] || npm ci
            exec npm run dev -- --host "$@"
          '';
        };
      };

      apps.build = with pkgs; rec {
        type = "app";
        meta.description = "Build the site from source.";
        program = writeShellApplication {
          inherit meta;
          name = "build";
          runtimeInputs = with self'.packages; [ nodejs ];
          text = ''
            ROOT="$(git rev-parse --show-toplevel)"
            [ -d "$ROOT/node_modules" ] || npm ci
            exec npm run build -- "$@"
          '';
        };
      };

      apps.astro = with pkgs; rec {
        type = "app";
        meta.description = "Run the astro package installed by npm.";
        program = writeShellApplication {
          inherit meta;
          name = "astro";
          runtimeInputs = with self'.packages; [ nodejs ];
          text = ''
            ROOT="$(git rev-parse --show-toplevel)"
            [ -d "$ROOT/node_modules" ] || npm ci
            exec npm run astro -- "$@"
          '';
        };
      };
    };
}
