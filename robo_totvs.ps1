Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing
Add-Type -AssemblyName Microsoft.VisualBasic

# ==========================================================
# CONFIGURAÇÃO DE VELOCIDADE (ajuste aqui se necessário)
# 1.0 = padrão | 1.5 = 50% mais lento (recomendado) | 2.0 = dobro do tempo
# ==========================================================
$multiplicador = 1.0
$atrasoDigitacaoMs = 250   # Tempo entre cada caractere digitado
$pausaTrocaCCMs = 3000     # Tempo base após Ctrl+S para o TOTVS abrir a próxima solicitação

# Variáveis de controle
$script:pausado = $false
$script:cancelado = $false

# Função de espera inteligente (permite clicar em Pausar/Cancelar a qualquer momento)
function Esperar-ComControle($ms) {
    $elapsed = 0
    while ($elapsed -lt $ms) {
        [System.Windows.Forms.Application]::DoEvents()
        if ($script:cancelado) { exit }
        while ($script:pausado) {
            [System.Windows.Forms.Application]::DoEvents()
            Start-Sleep -Milliseconds 100
            if ($script:cancelado) { exit }
        }
        Start-Sleep -Milliseconds 50
        $elapsed += 50
    }
}

# Função de pausa já multiplicada pela velocidade configurada
function Pausa($ms) {
    $tempoFinal = [int]($ms * $multiplicador)
    Esperar-ComControle $tempoFinal
}

function Digitar-Lento($texto) {
    foreach ($char in $texto.ToCharArray()) {
        if ($script:cancelado) { exit }
        while ($script:pausado) {
            [System.Windows.Forms.Application]::DoEvents()
            Start-Sleep -Milliseconds 100
            if ($script:cancelado) { exit }
        }
        [System.Windows.Forms.SendKeys]::SendWait($char.ToString())
        Esperar-ComControle $atrasoDigitacaoMs
    }
}

# 1. Selecionar arquivo CSV
$dialogo = New-Object System.Windows.Forms.OpenFileDialog
$dialogo.Filter = "Arquivos CSV (*.csv)|*.csv"
$dialogo.Title = "Selecione a planilha de itens para o TOTVS"
if ($dialogo.ShowDialog() -ne "OK") { exit }

$primeiraLinha = Get-Content $dialogo.FileName -TotalCount 1
$separador = if ($primeiraLinha -match ";") { ";" } else { "," }
$dados = Import-Csv -Path $dialogo.FileName -Delimiter $separador

$total = $dados.Count
if ($total -eq 0) {
    [System.Windows.Forms.MessageBox]::Show("A planilha está vazia!", "Erro")
    exit
}

# 2. Perguntar de qual item começar (útil para retomar após falha)
$entrada = [Microsoft.VisualBasic.Interaction]::InputBox(
    "Foram encontrados $total itens.`n`nA partir de qual item deseja iniciar?`n(Ex: 1 para o início, ou o número da linha onde falhou)",
    "Ponto de Início",
    "1"
)
if ([string]::IsNullOrWhiteSpace($entrada)) { exit }

$linhaInicial = 1
if (-not [int]::TryParse($entrada, [ref]$linhaInicial) -or $linhaInicial -lt 1 -or $linhaInicial -gt $total) {
    [System.Windows.Forms.MessageBox]::Show("Número inválido! Digite um valor entre 1 e $total.", "Erro")
    exit
}

# 3. Criar janelinha flutuante de controle (Pausar / Continuar / Cancelar)
$form = New-Object System.Windows.Forms.Form
$form.Text = "Controle Robô TOTVS"
$form.Size = New-Object System.Drawing.Size(300, 135)
$form.StartPosition = "Manual"
$tela = [System.Windows.Forms.Screen]::PrimaryScreen.WorkingArea
$form.Location = New-Object System.Drawing.Point(($tela.Width - 315), 20)
$form.TopMost = $true
$form.FormBorderStyle = "FixedToolWindow"

$lblStatus = New-Object System.Windows.Forms.Label
$lblStatus.Location = New-Object System.Drawing.Point(10, 10)
$lblStatus.Size = New-Object System.Drawing.Size(265, 25)
$lblStatus.Text = "Iniciando em 5 segundos..."
$form.Controls.Add($lblStatus)

$btnPausar = New-Object System.Windows.Forms.Button
$btnPausar.Location = New-Object System.Drawing.Point(10, 45)
$btnPausar.Size = New-Object System.Drawing.Size(130, 35)
$btnPausar.Text = "Pausar"
$btnPausar.Add_Click({
    $script:pausado = -not $script:pausado
    if ($script:pausado) {
        $btnPausar.Text = "Continuar"
        $lblStatus.Text = "PAUSADO - Clique em Continuar"
    } else {
        $btnPausar.Text = "Pausar"
        $lblStatus.Text = "Retomando em 3 seg..."
        $form.Refresh()
        Start-Sleep -Seconds 3
    }
})
$form.Controls.Add($btnPausar)

$btnCancelar = New-Object System.Windows.Forms.Button
$btnCancelar.Location = New-Object System.Drawing.Point(150, 45)
$btnCancelar.Size = New-Object System.Drawing.Size(125, 35)
$btnCancelar.Text = "Cancelar"
$btnCancelar.Add_Click({
    $script:cancelado = $true
    $form.Close()
})
$form.Controls.Add($btnCancelar)

$form.Add_FormClosing({
    $script:cancelado = $true
})

$form.Show()

# 4. Aviso inicial
[System.Windows.Forms.MessageBox]::Show("Iniciando do item $linhaInicial até o $total.`n`nApós clicar em OK, você terá 5 segundos para dar DOIS CLIQUES no campo 'Centro Custo' no TOTVS.", "Pronto para iniciar")
Esperar-ComControle 5000

# 5. Loop principal com troca automática de Centro de Custo
for ($i = ($linhaInicial - 1); $i -lt $total; $i++) {
    $numAtual = $i + 1
    $cc = $dados[$i].Centro_Custo.Trim()
    $prod = $dados[$i].Produto.Trim()
    $qtd = $dados[$i].Quantidade.Trim()

    $lblStatus.Text = "Item $numAtual/$total | CC: $cc | Prod: $prod"
    $form.Refresh()

    # PASSO 1: Digita Centro de Custo + ENTER + Pausa
    Digitar-Lento $cc
    Pausa 800
    [System.Windows.Forms.SendKeys]::SendWait("{ENTER}")
    Pausa 2500

    # PASSO 2: 2x Seta para Direita até Produto
    [System.Windows.Forms.SendKeys]::SendWait("{RIGHT}")
    Pausa 600
    [System.Windows.Forms.SendKeys]::SendWait("{RIGHT}")
    Pausa 600

    # PASSO 3: Digita Produto + Seta + Pausa para carregar Descrição/UM
    Digitar-Lento $prod
    Pausa 700
    [System.Windows.Forms.SendKeys]::SendWait("{RIGHT}")
    Pausa 2500

    # PASSO 4: Seta para Direita até Quantidade
    [System.Windows.Forms.SendKeys]::SendWait("{RIGHT}")
    Pausa 700

    # PASSO 5: Digita a Quantidade + ENTER
    Digitar-Lento $qtd
    Pausa 600
    [System.Windows.Forms.SendKeys]::SendWait("{ENTER}")
    Pausa 1200

    # PASSO 6: Verifica se há próximo item e se o Centro de Custo mudou
    if ($i -lt ($total - 1)) {
        $proximoCC = $dados[$i + 1].Centro_Custo.Trim()

        if ($proximoCC -ne $cc) {
            # Mudou o Centro de Custo: salva a solicitação atual e aguarda abrir a nova
            $lblStatus.Text = "Salvando CC $cc... próximo: $proximoCC"
            $form.Refresh()
            Pausa 800
            [System.Windows.Forms.SendKeys]::SendWait("^s")
            Pausa $pausaTrocaCCMs
        } else {
            # Mesmo Centro de Custo: apenas desce 1 linha
            [System.Windows.Forms.SendKeys]::SendWait("{DOWN}")
            Pausa 1200
        }
    }
}

# PASSO 7: Terminando o último item -> Ctrl + S para salvar
Pausa 800
[System.Windows.Forms.SendKeys]::SendWait("^s")

Pausa 1000
$form.Close()
[System.Windows.Forms.MessageBox]::Show("Concluído! Itens lançados (do $linhaInicial ao $total) e salvos.", "Sucesso")