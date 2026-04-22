#!/usr/bin/env zsh

# Defaults (users may override in ~/.zshrc before plugin loads)
: "${ZSH_PROXY_HOST:=127.0.0.1}"
: "${ZSH_PROXY_PORT:=7890}"
: "${ZSH_PROXY_ENABLED:=0}"

# Internal state (do not export)
typeset -g _ZSH_PROXY_SAVED=0
typeset -g _ZSH_PROXY_SAVED_http_proxy_SET=0
typeset -g _ZSH_PROXY_SAVED_https_proxy_SET=0
typeset -g _ZSH_PROXY_SAVED_all_proxy_SET=0
typeset -g _ZSH_PROXY_SAVED_HTTP_PROXY_SET=0
typeset -g _ZSH_PROXY_SAVED_HTTPS_PROXY_SET=0
typeset -g _ZSH_PROXY_SAVED_ALL_PROXY_SET=0
typeset -g _ZSH_PROXY_SAVED_http_proxy=""
typeset -g _ZSH_PROXY_SAVED_https_proxy=""
typeset -g _ZSH_PROXY_SAVED_all_proxy=""
typeset -g _ZSH_PROXY_SAVED_HTTP_PROXY=""
typeset -g _ZSH_PROXY_SAVED_HTTPS_PROXY=""
typeset -g _ZSH_PROXY_SAVED_ALL_PROXY=""

_zsh_proxy_err() {
  print -u2 -- "zsh-proxy: $*"
}

_zsh_proxy_is_valid_port() {
  local p="$1"
  [[ -n "$p" ]] || return 1
  [[ "$p" == <-> ]] || return 1
  (( p >= 1 && p <= 65535 )) || return 1
  return 0
}

_zsh_proxy_url() {
  print -r -- "http://${ZSH_PROXY_HOST}:${ZSH_PROXY_PORT}"
}

_zsh_proxy_save_env_once() {
  (( _ZSH_PROXY_SAVED )) && return 0

  if [[ -n "${http_proxy+x}" ]]; then
    _ZSH_PROXY_SAVED_http_proxy_SET=1
    _ZSH_PROXY_SAVED_http_proxy="$http_proxy"
  fi
  if [[ -n "${https_proxy+x}" ]]; then
    _ZSH_PROXY_SAVED_https_proxy_SET=1
    _ZSH_PROXY_SAVED_https_proxy="$https_proxy"
  fi
  if [[ -n "${all_proxy+x}" ]]; then
    _ZSH_PROXY_SAVED_all_proxy_SET=1
    _ZSH_PROXY_SAVED_all_proxy="$all_proxy"
  fi
  if [[ -n "${HTTP_PROXY+x}" ]]; then
    _ZSH_PROXY_SAVED_HTTP_PROXY_SET=1
    _ZSH_PROXY_SAVED_HTTP_PROXY="$HTTP_PROXY"
  fi
  if [[ -n "${HTTPS_PROXY+x}" ]]; then
    _ZSH_PROXY_SAVED_HTTPS_PROXY_SET=1
    _ZSH_PROXY_SAVED_HTTPS_PROXY="$HTTPS_PROXY"
  fi
  if [[ -n "${ALL_PROXY+x}" ]]; then
    _ZSH_PROXY_SAVED_ALL_PROXY_SET=1
    _ZSH_PROXY_SAVED_ALL_PROXY="$ALL_PROXY"
  fi

  _ZSH_PROXY_SAVED=1
}

_zsh_proxy_apply_env() {
  local url="$(_zsh_proxy_url)"
  export http_proxy="$url"
  export https_proxy="$url"
  export all_proxy="$url"
  export HTTP_PROXY="$url"
  export HTTPS_PROXY="$url"
  export ALL_PROXY="$url"
}

_zsh_proxy_restore_env() {
  (( _ZSH_PROXY_SAVED )) || return 0

  if (( _ZSH_PROXY_SAVED_http_proxy_SET )); then
    export http_proxy="$_ZSH_PROXY_SAVED_http_proxy"
  else
    unset http_proxy
  fi
  if (( _ZSH_PROXY_SAVED_https_proxy_SET )); then
    export https_proxy="$_ZSH_PROXY_SAVED_https_proxy"
  else
    unset https_proxy
  fi
  if (( _ZSH_PROXY_SAVED_all_proxy_SET )); then
    export all_proxy="$_ZSH_PROXY_SAVED_all_proxy"
  else
    unset all_proxy
  fi
  if (( _ZSH_PROXY_SAVED_HTTP_PROXY_SET )); then
    export HTTP_PROXY="$_ZSH_PROXY_SAVED_HTTP_PROXY"
  else
    unset HTTP_PROXY
  fi
  if (( _ZSH_PROXY_SAVED_HTTPS_PROXY_SET )); then
    export HTTPS_PROXY="$_ZSH_PROXY_SAVED_HTTPS_PROXY"
  else
    unset HTTPS_PROXY
  fi
  if (( _ZSH_PROXY_SAVED_ALL_PROXY_SET )); then
    export ALL_PROXY="$_ZSH_PROXY_SAVED_ALL_PROXY"
  else
    unset ALL_PROXY
  fi
}

proxy-port() {
  if [[ $# -eq 0 ]]; then
    print -r -- "${ZSH_PROXY_PORT}"
    return 0
  fi

  if [[ $# -ne 1 ]]; then
    _zsh_proxy_err "usage: proxy-port [port]"
    return 2
  fi

  local p="$1"
  if ! _zsh_proxy_is_valid_port "$p"; then
    _zsh_proxy_err "invalid port: $p (expected 1-65535)"
    return 1
  fi

  ZSH_PROXY_PORT="$p"
  return 0
}

proxy-on() {
  if [[ $# -gt 1 ]]; then
    _zsh_proxy_err "usage: proxy-on [port]"
    return 2
  fi

  if [[ $# -eq 1 ]]; then
    local p="$1"
    if ! _zsh_proxy_is_valid_port "$p"; then
      _zsh_proxy_err "invalid port: $p (expected 1-65535)"
      return 1
    fi
    ZSH_PROXY_PORT="$p"
  fi

  _zsh_proxy_save_env_once
  _zsh_proxy_apply_env
  ZSH_PROXY_ENABLED=1

  print -r -- "Proxy ON: ${ZSH_PROXY_HOST}:${ZSH_PROXY_PORT}"
  return 0
}

proxy-off() {
  _zsh_proxy_restore_env
  ZSH_PROXY_ENABLED=0
  print -r -- "Proxy OFF"
  return 0
}

proxy-enabled() {
  if [[ "$1" == "--print" ]]; then
    if [[ "${ZSH_PROXY_ENABLED}" == "1" ]]; then
      print -r -- "1"
    else
      print -r -- "0"
    fi
    return 0
  fi

  [[ "${ZSH_PROXY_ENABLED}" == "1" ]] && return 0
  return 1
}

