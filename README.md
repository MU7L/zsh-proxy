# zsh-proxy

An Oh My Zsh plugin to quickly enable/disable a local port-based proxy **in the current shell session** (default `7890`).

## Features

- Enable proxy with a local port (default `127.0.0.1:7890`)
- Disable proxy and restore previous environment variables (when possible)
- Configure port via global variables or commands
- Check whether proxy is enabled (script-friendly)

## Installation

Clone/copy this plugin into:

- `~/.oh-my-zsh/custom/plugins/zsh-proxy`

Enable it in `~/.zshrc`:

```zsh
plugins=(... zsh-proxy)
```

Reload:

```zsh
source ~/.zshrc
```

## Usage

### Enable proxy

```zsh
proxy-on
```

Or with an explicit port:

```zsh
proxy-on 7890
```

### Disable proxy

```zsh
proxy-off
```

### Get / set port

Print current port (just the number):

```zsh
proxy-port
```

Set port (updates config only; does not implicitly enable proxy):

```zsh
proxy-port 7890
```

### Check status

For scripting (enabled returns 0; disabled returns 1):

```zsh
if proxy-enabled; then
  echo "proxy is on"
else
  echo "proxy is off"
fi
```

## Theme integration: show proxy status in RPS1 (🚀)

If you use the `robbyrussell` theme, you can display a `🚀` in the right prompt (`RPS1`) when the proxy is enabled (based on `ZSH_PROXY_ENABLED=1/0`).

Add the snippet below to `~/.oh-my-zsh/themes/robbyrussell.zsh-theme` (or your custom theme file):

```zsh
proxy_rps1() {
  [[ "${ZSH_PROXY_ENABLED:-0}" == "1" ]] || return 0
  print -r -- "🚀 "
}

RPS1="\$(proxy_rps1)%{$fg[yellow]%}[%D{%H:%M:%S}]%{$reset_color%}"
```

## Command completion

This plugin ships a zsh completion script: `_zsh-proxy`, providing completion for:

- `proxy-on` (port argument hint)
- `proxy-off`
- `proxy-port` (port argument hint)
- `proxy-enabled` (`--print` option)

## Configuration

### Global variables (set in `.zshrc`)

```zsh
export ZSH_PROXY_HOST=127.0.0.1
export ZSH_PROXY_PORT=7890
```

> `ZSH_PROXY_ENABLED` is a runtime status flag (default `0`; `1` when enabled).

## Environment variables affected

When enabled, the plugin sets the following variables to `http://$ZSH_PROXY_HOST:$ZSH_PROXY_PORT`:

- `http_proxy` / `https_proxy` / `all_proxy`
- `HTTP_PROXY` / `HTTPS_PROXY` / `ALL_PROXY`

When disabled, it tries to restore previous values; if they did not exist, it unsets them.
