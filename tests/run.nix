# The check every release has to pass. The build machine has no GPU, so it checks everything up
# to the GPU: every program finds its libraries, the version matches, and `basalt serve` (with
# upstream's stand-in engine) answers a chat request through the packaged Python.
{ pkgs, basalt }:
pkgs.runCommand "basalt-run-test"
  {
    nativeBuildInputs = [
      pkgs.curl
      pkgs.glibc.bin
      pkgs.jq
    ];
  }
  ''
    for program in ${basalt}/bin/*; do
      libraries=$(ldd "$program")
      if grep 'not found' <<< "$libraries"; then
        echo "$program is missing a library"
        exit 1
      fi
    done

    version=$(${basalt}/bin/basalt --version)
    [ "$version" = "v${basalt.version}" ] || { echo "version is $version, expected v${basalt.version}"; exit 1; }

    ${basalt}/bin/basalt serve --mock-engine --port 18457 > serve.log 2>&1 &
    for _ in $(seq 60); do
      curl -fsS http://127.0.0.1:18457/v1/models > /dev/null 2>&1 && break
      sleep 0.5
    done

    reply=$(curl -fsS http://127.0.0.1:18457/v1/chat/completions \
      -H 'content-type: application/json' \
      -d '{"messages": [{"role": "user", "content": "hi"}], "max_tokens": 8}') \
      || { cat serve.log; exit 1; }
    echo "$reply" | jq -e '.usage.completion_tokens == 8' > /dev/null \
      || { echo "$reply"; cat serve.log; exit 1; }

    kill %1
    echo "basalt $version: libraries found, server answered" | tee $out
  ''
