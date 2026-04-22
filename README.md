# Shodan CLI Podman

Minimal Ubuntu-based container project for running the [Shodan CLI](https://www.shodan.io/) through Podman or Podman Compose with persistent login state and a mounted workspace for saving results.

This project bundles a clean vendored copy of a patched [`achillean/shodan-python`](https://github.com/achillean/shodan-python) checkout so the container avoids the current `pkg_resources` CLI failure on modern environments.

## What this project does

- Runs the official `shodan` Python CLI inside a small Ubuntu container.
- Persists `shodan init` credentials in a local `data/` directory.
- Mounts a host directory into `/workspace` so output files are easy to save and keep.
- Includes a separate upstream fix workspace plus a clean vendored source snapshot for the container image.
- Works as a local project and as an image you can publish to Docker Hub.

## Project layout

```text
.
├── Containerfile
├── compose.yaml
├── docker-entrypoint.sh
├── LICENSE
├── README.md
├── shodan-python-upstream/
└── vendor/shodan-python/
```

## Requirements

- Podman
- `podman compose` or `podman-compose`
- A Shodan account and API key

## Quick start

### 1. Build locally

```bash
podman compose build
```

The image installs Shodan from `vendor/shodan-python/`, not from PyPI.

### 2. Initialize the CLI

This stores your Shodan API key in `./data` on the host so you only need to do it once.

```bash
podman compose run --rm shodan init YOUR_API_KEY
```

You can also run the interactive form:

```bash
podman compose run --rm shodan init
```

### 3. Start using Shodan

Examples:

```bash
podman compose run --rm shodan myip
podman compose run --rm shodan info
podman compose run --rm shodan search apache
```

## Saving output

The compose file mounts a host directory into `/workspace`.

By default:

- Host path: `./output`
- Container path: `/workspace`

That means you can save results directly into your chosen mounted folder:

```bash
podman compose run --rm shodan search nginx --format json > ./output/nginx.json
podman compose run --rm shodan download /workspace/cisco-results cisco
podman compose run --rm shodan parse --fields ip_str,port /workspace/cisco-results.json.gz > ./output/cisco.txt
```

If you want a different output location, override the mount target on startup:

```bash
SHODAN_WORKSPACE=/absolute/path/to/your/results podman compose run --rm shodan search apache > /absolute/path/to/your/results/apache.txt
```

Or edit `compose.yaml`:

```yaml
volumes:
  - ./data:/data
  - /absolute/path/to/your/results:/workspace
```

## Running without Compose

You can use the image directly with Podman after building it:

```bash
podman build -t docker.io/your-dockerhub-username/shodan-cli:latest .
podman run --rm -it \
  -v "$(pwd)/data:/data" \
  -v "$(pwd)/output:/workspace" \
  docker.io/your-dockerhub-username/shodan-cli:latest init YOUR_API_KEY

podman run --rm -it \
  -v "$(pwd)/data:/data" \
  -v "$(pwd)/output:/workspace" \
  docker.io/your-dockerhub-username/shodan-cli:latest search apache
```

## Upstream fix workspace

The upstream repository checkout lives in `./shodan-python-upstream` and the local virtual environment lives in `./shodan-python-upstream/.venv-shodan-upstream`.

The Podman image itself builds from `./vendor/shodan-python`, which is a clean copy of the patched source without the upstream repo’s `.git` directory or local venv.

Useful commands:

```bash
cd shodan-python-upstream
. .venv-shodan-upstream/bin/activate
python -m unittest tests.test_cli
shodan version
```

## Pushing the upstream fix

If you want to send the code fix upstream, use the checkout in `./shodan-python-upstream` and push to your fork:

```bash
cd shodan-python-upstream
git checkout -b fix/pkg-resources-cli
git add shodan/__main__.py tests/test_cli.py
git commit -m "Replace pkg_resources CLI metadata lookups"
git remote -v
git push YOUR_FORK_REMOTE fix/pkg-resources-cli
```

Then open a pull request against `achillean/shodan-python`.

## Publish to Docker Hub

Replace `your-dockerhub-username` with your Docker Hub account name.

```bash
podman login docker.io
podman build -t docker.io/your-dockerhub-username/shodan-cli:latest .
podman push docker.io/your-dockerhub-username/shodan-cli:latest
```

## Docker Hub usage instructions

After you publish the image, other users can pull and run it like this:

### 1. Pull the image

```bash
podman pull docker.io/your-dockerhub-username/shodan-cli:latest
```

### 2. Create persistent directories

```bash
mkdir -p shodan-data shodan-output
```

### 3. Initialize Shodan

```bash
podman run --rm -it \
  -v "$(pwd)/shodan-data:/data" \
  -v "$(pwd)/shodan-output:/workspace" \
  docker.io/your-dockerhub-username/shodan-cli:latest init YOUR_API_KEY
```

### 4. Run commands

```bash
podman run --rm -it \
  -v "$(pwd)/shodan-data:/data" \
  -v "$(pwd)/shodan-output:/workspace" \
  docker.io/your-dockerhub-username/shodan-cli:latest info

podman run --rm -it \
  -v "$(pwd)/shodan-data:/data" \
  -v "$(pwd)/shodan-output:/workspace" \
  docker.io/your-dockerhub-username/shodan-cli:latest search microsoft > ./shodan-output/microsoft.txt
```

## Notes

- `shodan init` only needs to be run once per mounted `/data` directory.
- Anything written under `/workspace` is stored on the host.
- Shell redirection like `> ./output/results.txt` happens on the host, which is usually the simplest way to save command output.
- If you use `shodan download`, save into `/workspace/...` so the downloaded files stay on the host.
- The image runs as UID/GID `1000:1000` so rootless Podman can write to the mounted directories without creating root-owned files.
- The container image currently installs the vendored patched source snapshot until the fix is available in an upstream release.

## License

This project is released under the MIT License. See [LICENSE](LICENSE).
