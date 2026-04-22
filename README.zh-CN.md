# zsh-proxy

一个 Oh My Zsh 插件，用于在**当前终端会话**快速开启/关闭本地端口代理（默认 `7890`）。

## 功能

- 在终端启动端口代理（默认 `127.0.0.1:7890`）
- 在终端结束代理并恢复原环境变量（若可用）
- 支持通过全局变量或命令修改端口号
- 提供方法判断代理是否已开启（适合脚本判断）

## 安装

将本仓库放到：

- `~/.oh-my-zsh/custom/plugins/zsh-proxy`

然后在 `~/.zshrc` 中启用：

```zsh
plugins=(... zsh-proxy)
```

重载：

```zsh
source ~/.zshrc
```

## 使用

### 开启代理

```zsh
proxy-on
```

或指定端口：

```zsh
proxy-on 7890
```

### 关闭代理

```zsh
proxy-off
```

### 查看/设置端口

查看当前端口（输出纯数字）：

```zsh
proxy-port
```

设置端口（只修改配置，不会自动开启代理）：

```zsh
proxy-port 7890
```

### 判断是否已开启

用于脚本判断（开启返回 0；关闭返回 1）：

```zsh
if proxy-enabled; then
  echo "proxy is on"
else
  echo "proxy is off"
fi
```

## 主题集成：在 RPS1 显示代理状态（🚀）

如果你使用 `robbyrussell` 主题，可以在右侧提示（`RPS1`）里显示一个 `🚀`，用于表示代理已开启（依赖 `ZSH_PROXY_ENABLED=1/0`）。

将以下内容加入 `~/.oh-my-zsh/themes/robbyrussell.zsh-theme`（或等价的自定义主题文件）：

```zsh
proxy_rps1() {
  [[ "${ZSH_PROXY_ENABLED:-0}" == "1" ]] || return 0
  print -r -- "🚀 "
}

RPS1="\$(proxy_rps1)%{$fg[yellow]%}[%D{%H:%M:%S}]%{$reset_color%}"
```

## 命令补全

本插件提供 zsh 命令补全脚本：`_zsh-proxy`，为以下命令提供参数/选项补全：

- `proxy-on`（端口参数提示）
- `proxy-off`
- `proxy-port`（端口参数提示）
- `proxy-enabled`（`--print` 选项补全）

## 配置

### 全局变量（可在 `.zshrc` 中设置）

```zsh
export ZSH_PROXY_HOST=127.0.0.1
export ZSH_PROXY_PORT=7890
```

> `ZSH_PROXY_ENABLED` 是运行时状态变量，默认 `0`；开启后为 `1`。

## 影响的环境变量

开启时会设置以下变量为 `http://$ZSH_PROXY_HOST:$ZSH_PROXY_PORT`：

- `http_proxy` / `https_proxy` / `all_proxy`
- `HTTP_PROXY` / `HTTPS_PROXY` / `ALL_PROXY`

关闭时会尽量恢复开启前的值；若开启前不存在则会 `unset`。
