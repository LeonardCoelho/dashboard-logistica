# Gera data/base de dados.xlsx com dados 100% sintéticos (nenhum dado real de empresa).
# Uso (na raiz do projeto):  powershell -ExecutionPolicy Bypass -File scripts\gerar_base_sintetica.ps1
# A semente fixa faz o arquivo sair sempre igual.

param([string]$Saida = '', [int]$Linhas = 11000, [int]$Semente = 2025)

$ErrorActionPreference = 'Stop'
if (-not $Saida) { $Saida = Join-Path (Split-Path -Parent $MyInvocation.MyCommand.Path) '..\data\base de dados.xlsx' }
Add-Type -AssemblyName System.IO.Compression
$rnd = New-Object System.Random $Semente
$inv = [Globalization.CultureInfo]::InvariantCulture

function Sortear($itens, $pesos) {
    $total = ($pesos | Measure-Object -Sum).Sum; $x = $rnd.NextDouble() * $total; $acc = 0
    for ($i = 0; $i -lt $itens.Count; $i++) { $acc += $pesos[$i]; if ($x -le $acc) { return $itens[$i] } }
    return $itens[-1]
}
function Entre([double]$a, [double]$b) { $a + $rnd.NextDouble() * ($b - $a) }

# ---------- cadastros fictícios ----------
$origens = @('JUNDIAI', 'POUSO ALEGRE', 'CURITIBA', 'GOIANIA', 'FEIRA DE SANTANA')
$pesoOrigem = @(35, 20, 15, 15, 15)

$destinos = @(
    'SAO PAULO|SP', 'GUARULHOS|SP', 'CAMPINAS|SP', 'SANTOS|SP', 'SOROCABA|SP', 'RIBEIRAO PRETO|SP', 'BAURU|SP',
    'SAO JOSE DO RIO PRETO|SP', 'PRESIDENTE PRUDENTE|SP', 'MARILIA|SP', 'RIO DE JANEIRO|RJ', 'NITEROI|RJ',
    'DUQUE DE CAXIAS|RJ', 'CAMPOS DOS GOYTACAZES|RJ', 'BELO HORIZONTE|MG', 'UBERLANDIA|MG', 'JUIZ DE FORA|MG',
    'MONTES CLAROS|MG', 'VITORIA|ES', 'VILA VELHA|ES', 'CURITIBA|PR', 'LONDRINA|PR', 'MARINGA|PR', 'CASCAVEL|PR',
    'FLORIANOPOLIS|SC', 'JOINVILLE|SC', 'BLUMENAU|SC', 'CHAPECO|SC', 'PORTO ALEGRE|RS', 'CAXIAS DO SUL|RS',
    'PELOTAS|RS', 'SANTA MARIA|RS', 'GOIANIA|GO', 'ANAPOLIS|GO', 'BRASILIA|DF', 'CAMPO GRANDE|MS', 'DOURADOS|MS',
    'CUIABA|MT', 'RONDONOPOLIS|MT', 'SALVADOR|BA', 'VITORIA DA CONQUISTA|BA', 'RECIFE|PE', 'CARUARU|PE',
    'FORTALEZA|CE', 'JUAZEIRO DO NORTE|CE', 'NATAL|RN', 'JOAO PESSOA|PB', 'MACEIO|AL', 'ARACAJU|SE',
    'TERESINA|PI', 'SAO LUIS|MA', 'BELEM|PA', 'MANAUS|AM', 'PORTO VELHO|RO', 'PALMAS|TO'
)
$pesoDestino = foreach ($d in $destinos) { $uf = $d.Split('|')[1]; if ($uf -eq 'SP') { 6 } elseif ($uf -in 'RJ', 'MG', 'PR', 'RS', 'SC') { 3 } else { 1.5 } }

$transportadoras = 1..20 | ForEach-Object { "TransFicticia_$_" }
$pesoTransp = 1..20 | ForEach-Object { 1 / [math]::Pow($_, 1.1) }   # concentração tipo Pareto

$perfis = @(
    @{ n = 'VAN SECA'; cx = 150, 400; frete = 600, 1500 }, @{ n = 'VAN FRIA'; cx = 150, 400; frete = 800, 1900 },
    @{ n = 'VUC SECO'; cx = 300, 700; frete = 900, 2200 }, @{ n = 'VUC FRIO'; cx = 300, 700; frete = 1200, 2800 },
    @{ n = '3/4 SECO'; cx = 500, 1000; frete = 1300, 3000 }, @{ n = '3/4 FRIO'; cx = 500, 1000; frete = 1700, 3800 },
    @{ n = 'TOCO SECO'; cx = 800, 1500; frete = 1800, 4200 }, @{ n = 'TOCO FRIO'; cx = 800, 1500; frete = 2300, 5200 },
    @{ n = 'TRUCK SECO'; cx = 1200, 2200; frete = 2500, 6000 }, @{ n = 'TRUCK FRIO'; cx = 1200, 2200; frete = 3200, 7500 },
    @{ n = 'CAR. SECA'; cx = 2000, 4000; frete = 4000, 11000 }, @{ n = 'CAR. FRIA'; cx = 2000, 4000; frete = 5200, 14000 }
)
$pesoPerfil = @(6, 4, 9, 7, 6, 4, 8, 6, 10, 8, 18, 14)

# ---------- linhas ----------
$cab = 'OC', 'TIPO_OPERAÇÃO', 'CIDADE_ORIGEM', 'CIDADE_DESTINO', 'UF_DESTINO', 'QTDE_CAIXAS', 'TRANSPORTADORA',
       'PERFIL_VEÍCULO', 'DATA_PLANEJADA', 'DATA_REALIZADA_CD', 'DATA_SAÍDA_CD', 'TEMPO_PÁTIO_CD',
       'STATUS_CHEGADA_CD', 'FRETE_TRANSPORTADORA', 'ARMAZENAGEM'
$inicio = [datetime]'2025-01-01'
$linhasDados = New-Object System.Collections.Generic.List[object]
$oc = 70000000
for ($i = 0; $i -lt $Linhas; $i++) {
    $oc += $rnd.Next(1, 40)
    $p = Sortear $perfis $pesoPerfil
    $dest = (Sortear $destinos $pesoDestino).Split('|')
    $plan = $inicio.AddDays($rnd.Next(0, 365)).AddHours($rnd.Next(0, 24)).AddMinutes(15 * $rnd.Next(0, 4))
    $atrasoMin = [int]((Entre -1 1) * (Entre 0 1) * 360)          # entre -6h e +6h, concentrado perto de 0
    $real = $plan.AddMinutes($atrasoMin).AddSeconds($rnd.Next(0, 60))
    $patio = [TimeSpan]::FromSeconds($rnd.Next(1200, 43200))     # 20 min a 12 h no pátio
    $saidaCD = $real.Add($patio)
    $linhasDados.Add(@(
        $oc,
        (Sortear @('Vendas', 'Transferência') @(85, 15)),
        (Sortear $origens $pesoOrigem),
        $dest[0], $dest[1],
        [int](Entre $p.cx[0] $p.cx[1]),
        (Sortear $transportadoras $pesoTransp),
        $p.n,
        $plan, $real, $saidaCD,
        ('{0:00}:{1:00}:{2:00}' -f [int][math]::Floor($patio.TotalHours), $patio.Minutes, $patio.Seconds),
        $(if ($atrasoMin -gt 30) { 'ATRASADO' } else { 'NO PRAZO' }),
        [math]::Round((Entre $p.frete[0] $p.frete[1]), 2),
        (Sortear @('SIM', 'NÃO') @(30, 70))
    ))
}

# ---------- escrita do .xlsx (Open XML mínimo) ----------
function Esc([string]$s) { [Security.SecurityElement]::Escape($s) }
function Col([int]$n) { $s = ''; while ($n -gt 0) { $m = ($n - 1) % 26; $s = [char](65 + $m) + $s; $n = [int][math]::Floor(($n - 1) / 26) }; $s }
$sb = New-Object System.Text.StringBuilder
[void]$sb.Append('<?xml version="1.0" encoding="UTF-8" standalone="yes"?><worksheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main"><sheetViews><sheetView workbookViewId="0"><pane ySplit="1" topLeftCell="A2" activePane="bottomLeft" state="frozen"/></sheetView></sheetViews><sheetData>')
$todas = @(, $cab) + $linhasDados
for ($r = 0; $r -lt $todas.Count; $r++) {
    [void]$sb.Append("<row r=`"$($r + 1)`">")
    $lin = $todas[$r]
    for ($c = 0; $c -lt $lin.Count; $c++) {
        $ref = (Col ($c + 1)) + ($r + 1); $v = $lin[$c]
        if ($v -is [datetime]) { [void]$sb.Append("<c r=`"$ref`" s=`"1`"><v>$($v.ToOADate().ToString($inv))</v></c>") }
        elseif ($v -is [int] -or $v -is [double] -or $v -is [decimal]) { [void]$sb.Append("<c r=`"$ref`"><v>$(([double]$v).ToString($inv))</v></c>") }
        else { [void]$sb.Append("<c r=`"$ref`" t=`"inlineStr`"" + $(if ($r -eq 0) { ' s="2"' } else { '' }) + "><is><t>$(Esc $v)</t></is></c>") }
    }
    [void]$sb.Append('</row>')
}
[void]$sb.Append('</sheetData></worksheet>')

$partes = [ordered]@{
    '[Content_Types].xml'        = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?><Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types"><Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/><Default Extension="xml" ContentType="application/xml"/><Override PartName="/xl/workbook.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.sheet.main+xml"/><Override PartName="/xl/worksheets/sheet1.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.worksheet+xml"/><Override PartName="/xl/styles.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.styles+xml"/><Override PartName="/docProps/core.xml" ContentType="application/vnd.openxmlformats-package.core-properties+xml"/></Types>'
    '_rels/.rels'                = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?><Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships"><Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="xl/workbook.xml"/><Relationship Id="rId2" Type="http://schemas.openxmlformats.org/package/2006/relationships/metadata/core-properties" Target="docProps/core.xml"/></Relationships>'
    'docProps/core.xml'          = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?><cp:coreProperties xmlns:cp="http://schemas.openxmlformats.org/package/2006/metadata/core-properties" xmlns:dc="http://purl.org/dc/elements/1.1/"><dc:title>Base sintetica</dc:title><dc:creator>gerar_base_sintetica.ps1</dc:creator></cp:coreProperties>'
    'xl/workbook.xml'            = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?><workbook xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main" xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships"><sheets><sheet name="Planilha1" sheetId="1" r:id="rId1"/></sheets></workbook>'
    'xl/_rels/workbook.xml.rels' = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?><Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships"><Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/worksheet" Target="worksheets/sheet1.xml"/><Relationship Id="rId2" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/styles" Target="styles.xml"/></Relationships>'
    'xl/styles.xml'              = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?><styleSheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main"><numFmts count="1"><numFmt numFmtId="164" formatCode="dd/mm/yyyy hh:mm:ss"/></numFmts><fonts count="2"><font><sz val="11"/><name val="Calibri"/></font><font><b/><sz val="11"/><name val="Calibri"/></font></fonts><fills count="2"><fill><patternFill patternType="none"/></fill><fill><patternFill patternType="gray125"/></fill></fills><borders count="1"><border/></borders><cellStyleXfs count="1"><xf/></cellStyleXfs><cellXfs count="3"><xf/><xf numFmtId="164" applyNumberFormat="1"/><xf fontId="1" applyFont="1"/></cellXfs></styleSheet>'
    'xl/worksheets/sheet1.xml'   = $sb.ToString()
}
if ([IO.Path]::IsPathRooted($Saida)) { $destino = [IO.Path]::GetFullPath($Saida) }
else { $destino = [IO.Path]::GetFullPath((Join-Path (Get-Location) $Saida)) }
New-Item -ItemType Directory -Force (Split-Path $destino) | Out-Null
if (Test-Path $destino) { Remove-Item -LiteralPath $destino }
$fs = [IO.File]::Open($destino, 'CreateNew')
$zip = New-Object System.IO.Compression.ZipArchive($fs, [IO.Compression.ZipArchiveMode]::Create)
$utf8 = New-Object System.Text.UTF8Encoding($false)
foreach ($k in $partes.Keys) { $w = New-Object IO.StreamWriter($zip.CreateEntry($k).Open(), $utf8); $w.Write($partes[$k]); $w.Close() }
$zip.Dispose(); $fs.Dispose()

$cx = ($linhasDados | ForEach-Object { $_[5] } | Measure-Object -Sum).Sum
$fr = ($linhasDados | ForEach-Object { $_[13] } | Measure-Object -Sum).Sum
$atr = @($linhasDados | Where-Object { $_[12] -eq 'ATRASADO' }).Count
"Gerado: $destino"
"Linhas: $($linhasDados.Count) | Caixas: {0:N0} | Frete: R$ {1:N0} | Atrasados: {2:P0}" -f $cx, $fr, ($atr / $linhasDados.Count)
