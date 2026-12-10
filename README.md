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


## Testar a expedição do Atlas

Abra `Atlas-Copia1.rbxl` no Roblox Studio. Na pasta `mmorpg`, execute
`rojo serve` e conecte o plugin Rojo ao lugar aberto. O mapa vem do
`.rbxl` e os scripts da expedição vêm do Rojo. Use Play Solo para testar.

O personagem nasce de frente para o Santuário. Consulte a mesa de expedição,
siga as pedras douradas até o lago em B01 e as turquesa até a nascente em B02.
Na nascente, o retorno rápido fica disponível após os dois registros.
Também dá para voltar a pé. Conclua a expedição na mesa do Santuário.
O progresso dura a sessão e atravessa o renascimento do personagem.
