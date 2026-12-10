# Planejamento do MMORPG Atlas

| Ordem | Entrega | Critério para avançar |
| --- | --- | --- |
| 1 | Ciclo jogável com entrada, combate PvE, farm, itens, inventário e progresso salvo. | Um jogador entra, derrota um inimigo, recebe e usa o saque, sai e recupera o progresso ao voltar. |
| 2 | Missões iniciais de coleta e combate, com objetivos, progresso e recompensas. Economia básica com moeda obtida em atividades e gasta em NPCs. | O jogador conclui o tutorial e sua primeira missão. Reentrar ou repetir o resgate preserva o progresso e impede pagamento duplicado. Compras e vendas atualizam saldo e inventário corretamente. |
| 3 | Classes com papéis e habilidades básicas. Trabalhos com tarefas remuneradas e profissões com prática, receitas e produção de itens. | O jogador usa a habilidade de sua classe em PvE, recebe uma única vez pelo trabalho concluído e fabrica um item consumindo os materiais corretos. A progressão persiste ao reconectar. |
| 4 | Montarias com desbloqueio, montagem e desmontagem. | O jogador desbloqueia, monta, desmonta e recupera o acesso à montaria após reconectar. Áreas restritas aplicam a regra definida para combate e locomoção. |
| 5 | PvP em arena opcional e guildas com criação, convite, saída e cargos. | Dois jogadores terminam um duelo. A área segura protege quem está fora da arena. As permissões da guilda permanecem corretas após reconectar. |
| 6 | Trocas diretas entre jogadores com prévia da oferta e confirmação das duas partes. | Os dois lados recebem a oferta aceita. Alterar a oferta invalida as confirmações. Cancelar ou desconectar preserva os itens de ambos. |
| 7 | Bases de guilda com construção, melhorias, custos e permissões. | Membros autorizados constroem e melhoram a base. Custos, autoria e construções permanecem corretos após reconexão. |
| 8 | Raid cooperativa PvE com entrada em grupo, chefe, vitória, derrota e recompensa. Avaliar ataques a bases depois, com dependência de PvP, guildas e bases. | Um grupo conclui a raid e cada participante elegível recebe a recompensa uma vez. Derrota e desconexão têm resultados previsíveis. |

## Decisões para o debate

- Definir o ritmo de progressão, as fontes e os gastos de moeda e quais itens podem entrar em trocas. Testar essa relação no ciclo de farm e missões antes de liberar trocas.
- Definir quantas classes entram na primeira versão, como seus papéis se complementam em grupos e se a troca de classe terá custo ou restrições.
- Definir quais trabalhos pagam por tarefa e quais profissões evoluem com prática. Decidir como recompensas, receitas e materiais se ligam ao farm, às missões, à economia e às trocas.
- Definir como desbloquear a primeira montaria, quanto ela encurta os trajetos e onde pode ser usada. Testar a rota inicial a pé para calibrar o ganho de mobilidade.
- Confirmar se a primeira base será de guilda, quem pode construir e como tratar a saída de um membro ou a mudança de liderança.
- Confirmar se o escopo de raids inclui ataques a bases. Se incluir, definir janelas, defesa offline e limites de perda antes de iniciar essa variante.
- Detalhar os sistemas adicionais à medida que forem definidos, com dependências e critérios de aceite próprios.

## Liberação do teste do Kevin

Validar cada etapa internamente desde o primeiro ciclo jogável. Convidar o Kevin somente quando o escopo combinado estiver implementado em uma build identificada, houver evidência dos testes internos de cada sistema incluído e o roteiro de teste estiver pronto. Antes do convite, executar a jornada completa com jogador novo e retornando, testar os sistemas multiplayer com mais de uma conta e corrigir falhas que bloqueiem a progressão ou causem perda ou duplicação de itens e moeda.
