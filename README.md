# mmorpg — Roblox

MMORPG no Roblox, desenvolvido por Kevin + amigo, com ajuda de Queridão (Muse), Claude Code e Codex.

## Como rodar (parte 1)
1. Clone o repo:
   ```bash
   git clone https://github.com/davim74744/mmorpg.git
   cd mmorpg
   ```
2. Instale o Rojo: https://rojo.space/docs/v7/getting-started/installation/
3. Rode o sync:
   ```bash
   rojo serve
   ```
4. No Roblox Studio, abra um Baseplate, conecte o plugin do Rojo e ative o MCP em Assistant → … → Manage MCP Servers.

## Estrutura
```
src/
  ServerScriptService/  -- lógica do servidor (Main.server.lua)
  ReplicatedStorage/Shared/ -- código compartilhado (Config.lua)
  StarterPlayer/StarterPlayerScripts/ -- código do cliente
default.project.json  -- mapa Rojo: arquivos -> Studio
AGENTS.md  -- regras para as IAs (Claude / Codex / Queridão)
```

## Regras rápidas
- Uma tarefa por vez, nunca duas IAs no mesmo script ao mesmo tempo.
- Sempre testar com Play Solo antes do push.
- `git pull` antes de começar, `git push` ao terminar uma tarefa.
