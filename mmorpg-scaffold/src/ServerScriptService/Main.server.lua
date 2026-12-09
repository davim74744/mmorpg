-- Main.server.lua — ponto de entrada do servidor
-- Parte 1: só confirma que o jogo subiu

print("[mmorpg] Servidor iniciado")

game:GetService("Players").PlayerAdded:Connect(function(player)
	print("[mmorpg] Jogador entrou:", player.Name)
end)
