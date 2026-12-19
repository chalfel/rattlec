# rattlec

A Docker image with [Rattle](https://github.com/anthropics/rattle)'s compiler already built, so that CI
can check a Rattle project's proofs without the hour or two that bootstrapping the compiler takes.

```
ghcr.io/chalfel/rattlec:latest
```

This is not Anthropic's: it is their sources, and the compiler that their `bootstrap.sh` built from
them, packed by somebody else. See `/opt/rattle-src/LICENSE` and `NOTICE` in the image.

## What is in it

| | |
|---|---|
| `/opt/rattle-src` | A checkout of Rattle, with its compiler at `rattle/build/rattle` |
| `rattle` | The compiler, on the `PATH` |
| `bazel` | Bazelisk |
| `/etc/bazel.bazelrc` | Has Bazel work in `/opt/bazel/output`, where the standard library's proofs are already checked |
| `python3`, `git`, `gcc` | For tests and for Bazel |

The label `dev.rattle.commit` says which commit of Rattle it is. Each image is also tagged with the
release of this repository that it was built from, such as `rattle-3237c1496bb7`.

## Using it in GitHub Actions

A Rattle module names its compiler with a `local_path_override`. Wherever yours points, link that path
to `/opt/rattle-src/rattle`:

```yaml
jobs:
  proofs:
    runs-on: ubuntu-latest
    container: ghcr.io/chalfel/rattlec:latest
    steps:
      - uses: actions/checkout@v4
      # MODULE.bazel says `path = "../rattle-src/rattle"`.
      - run: ln -s /opt/rattle-src ../rattle-src
      - run: bazel test //...
```

[coil](https://github.com/chalfel/coil), [venom](https://github.com/chalfel/venom),
[fang](https://github.com/chalfel/fang) and [venom-todo](https://github.com/chalfel/venom-todo) are
checked this way.

## Using it by hand

```sh
docker run --rm -it -v "$PWD:/work" ghcr.io/chalfel/rattlec
ln -s /opt/rattle-src ../rattle-src && bazel test //...
```

Rattle only targets x86-64 Linux, and so does the image.

## Making a new one

Rattle publishes no built compiler, so one is bootstrapped by hand and uploaded here:

```sh
git clone https://github.com/anthropics/rattle ~/rattle-src
(cd ~/rattle-src/rattle && ./bootstrap.sh)   # an hour or two
./pack.sh ~/rattle-src                        # uploads a release, and prints its name
gh workflow run image --repo chalfel/rattlec -f release=rattle-...
```

The workflow builds the image from that release, checks the standard library's proofs to fill the
caches, and pushes it.

## License

Apache-2.0, like Rattle.
