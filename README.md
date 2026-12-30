Automação RPA — Solicitação ao Armazém (TOTVS Protheus)

Solução de automação de processos (RPA) desenvolvida nativamente com PowerShell (.ps1) e Batch (.bat) para automatizar o lançamento em lote de solicitações no módulo Estoque/Custos (aba Solicitar) do ERP TOTVS Protheus.

A História e o Problema Resolvido

Na rotina diária do almoxarifado, eu observava o jovem aprendiz realizando manualmente o lançamento das solicitações de materiais no sistema — um processo em que dezenas de itens precisavam ser digitados um a um (Centro de Custo, Código do Produto e Quantidade) até o salvamento de cada requisição.
Como estudante de Análise e Desenvolvimento de Sistemas (ADS), enxerguei ali uma oportunidade clara de melhoria operacional. Pesquisei formas de automatizar essa tarefa respeitando as políticas de segurança e governança do ambiente corporativo — onde não há instalação de softwares ou bibliotecas externas — e vi que era totalmente possível construir uma solução utilizando apenas recursos nativos do próprio Windows (System.Windows.Forms, System.Drawing e Microsoft.VisualBasic).

Como a Solução Funciona

1. Leitura da Tabela (solicitacao_exemplo.csv): O script detecta automaticamente o delimitador do arquivo CSV (; ou ,) e valida se há registros para processar.
2. Inicialização Silenciosa (iniciar_robo.bat): Configura a política local (ExecutionPolicy Bypass), aponta para o diretório relativo (%~dp0) e inicia o motor PowerShell em segundo plano.
3. Execução Controlada (robo_totvs.ps1): Preenche sequencialmente cada campo na tela de Solicitação ao Armazém do Protheus, gerenciando pausas sincronizadas para o carregamento das descrições e unidades de medida.

Diferenciais Técnicos Implementados

• Quebra Inteligente por Centro de Custo: Compara a linha atual com a próxima ($proximoCC -ne $cc); quando o Centro de Custo muda, o robô salva a solicitação atual (Ctrl + S) e aguarda a abertura da nova tela; quando permanece o mesmo, apenas avança para a linha seguinte.
• Painel Flutuante em Tempo Real: Janela TopMost no canto superior direito exibindo o progresso (Item X/Total), Centro de Custo ativo e botões de Pausar, Continuar e Cancelar sem travar a interface (Application.DoEvents()).
• Retomada por Ponto de Falha: Permite iniciar a execução a partir de qualquer linha da planilha caso ocorra instabilidade na rede ou no ERP.
• Calibragem Dinâmica de Velocidade: Multiplicador global de tempo ($multiplicador) e digitação cadenciada para evitar atropelamento de teclas conforme a resposta do servidor.

Arquivos do Repositório

• iniciar_robo.bat: Atalho de inicialização do robô.
• robo_totvs.ps1: Script principal com a lógica de leitura CSV, interface de controle e automação de teclado.
• solicitacao_exemplo.csv: Planilha modelo com dados fictícios demonstrando o layout de entrada.

Como Executar

1. Abra a rotina de Solicitação ao Armazém no TOTVS Protheus (módulo Estoque/Custos).
2. Execute o arquivo iniciar_robo.bat.
3. Selecione o arquivo .csv estruturado conforme o modelo solicitacao_exemplo.csv.
4. Informe a linha inicial, dê duplo clique no campo Centro Custo do ERP dentro da contagem de 5 segundos e acompanhe o lançamento pelo painel flutuante.
Nota: Todos os arquivos e exemplos deste repositório utilizam códigos, centros de custo e quantidades fictícias para preservar a confidencialidade do ambiente corporativo.

Como me encontrar
LinkedIn: https://www.linkedin.com/in/southiagosantos-dev
E-mail: sou.thiago.dev@gmail.com
