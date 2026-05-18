#!/usr/bin/env bash
# =============================================================================
# provision.sh — Provisionamento da VM: Instala e configura o Nginx
# =============================================================================

set -euo pipefail

# ---------------------------------------------------------------------------
# Variáveis
# ---------------------------------------------------------------------------
SITE_DIR="/var/www/html"
SYNCED_DIR="/vagrant_data"
NGINX_CONF="/etc/nginx/sites-available/default"
VIACEP_URL="https://viacep.com.br/exemplo/jquery/"

# ---------------------------------------------------------------------------
# 1. Atualizar pacotes do sistema
# ---------------------------------------------------------------------------
echo "==> [1/5] Atualizando lista de pacotes..."
apt-get update -y -qq

# ---------------------------------------------------------------------------
# 2. Instalar dependências: nginx + wget + curl
# ---------------------------------------------------------------------------
echo "==> [2/5] Instalando Nginx, wget e curl..."
apt-get install -y -qq nginx wget curl

# ---------------------------------------------------------------------------
# 3. Baixar o site de exemplo do ViaCEP para a pasta sincronizada
# ---------------------------------------------------------------------------
echo "==> [3/5] Baixando arquivos do site ViaCEP (jQuery)..."

# Garantir que o diretório de destino exista
mkdir -p "$SYNCED_DIR"

# Baixar a página principal e os assets do exemplo jQuery do ViaCEP
# wget com mirror para seguir links relativos dentro do domínio
wget \
  --mirror \
  --convert-links \
  --adjust-extension \
  --no-parent \
  --no-host-directories \
  --directory-prefix="$SYNCED_DIR" \
  --quiet \
  "$VIACEP_URL" || true

# Verificação de fallback: se o wget não trouxe o index, cria uma página simples
if [ ! -f "$SYNCED_DIR/index.html" ]; then
  echo "==> [3/5] Fallback: criando index.html manual com o exemplo ViaCEP (jQuery)..."
  cat > "$SYNCED_DIR/index.html" << 'HTML'
<!DOCTYPE html>
<html lang="pt-BR">
<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0"/>
  <title>ViaCEP – Exemplo jQuery</title>
  <style>
    body { font-family: Arial, sans-serif; max-width: 640px; margin: 60px auto; padding: 0 16px; }
    h1   { color: #2c3e50; }
    label { display: block; margin-top: 12px; font-weight: bold; }
    input { width: 100%; padding: 8px; margin-top: 4px; box-sizing: border-box; border: 1px solid #ccc; border-radius: 4px; }
    button { margin-top: 16px; padding: 10px 24px; background: #2980b9; color: #fff; border: none; border-radius: 4px; cursor: pointer; }
    button:hover { background: #1a6fa0; }
    #resultado { margin-top: 24px; background: #f4f4f4; padding: 16px; border-radius: 4px; display: none; }
    #resultado pre { margin: 0; white-space: pre-wrap; word-break: break-word; }
  </style>
</head>
<body>
  <h1>Consulta de CEP – ViaCEP</h1>
  <p>Digite um CEP para consultar os dados de endereço via <strong>ViaCEP API</strong>.</p>

  <label for="cep">CEP:</label>
  <input type="text" id="cep" maxlength="9" placeholder="Ex.: 01310-100" />

  <button onclick="buscarCep()">Buscar</button>

  <div id="resultado">
    <strong>Resultado:</strong>
    <pre id="json"></pre>
  </div>

  <script src="https://code.jquery.com/jquery-3.7.1.min.js"></script>
  <script>
    function limparCep(cep) {
      return cep.replace(/\D/g, '');
    }

    function buscarCep() {
      var cep = limparCep($('#cep').val());

      if (cep.length !== 8) {
        alert('CEP inválido. Digite 8 dígitos.');
        return;
      }

      $.getJSON('https://viacep.com.br/ws/' + cep + '/json/', function(dados) {
        if ('erro' in dados) {
          $('#json').text('CEP não encontrado.');
        } else {
          $('#json').text(JSON.stringify(dados, null, 2));
        }
        $('#resultado').fadeIn();
      }).fail(function() {
        alert('Erro ao consultar o CEP. Verifique sua conexão.');
      });
    }

    // Permite pressionar Enter no campo CEP
    $('#cep').on('keypress', function(e) {
      if (e.which === 13) buscarCep();
    });
  </script>
</body>
</html>
HTML
fi

# Definir permissões corretas nos arquivos do site
chown -R www-data:www-data "$SYNCED_DIR"
chmod -R 755 "$SYNCED_DIR"

# ---------------------------------------------------------------------------
# 4. Configurar o Nginx para servir a pasta sincronizada
# ---------------------------------------------------------------------------
echo "==> [4/5] Configurando Nginx..."

cat > "$NGINX_CONF" << NGINX_CONFIG
server {
    listen 80 default_server;
    listen [::]:80 default_server;

    # Raiz do site aponta para a pasta sincronizada com o host
    root $SYNCED_DIR;
    index index.html index.htm;

    server_name _;

    location / {
        try_files \$uri \$uri/ =404;
    }

    # Logs
    access_log /var/log/nginx/viacep_access.log;
    error_log  /var/log/nginx/viacep_error.log;
}
NGINX_CONFIG

# Testar sintaxe da configuração do Nginx
nginx -t

# ---------------------------------------------------------------------------
# 5. Reiniciar e habilitar o Nginx na inicialização
# ---------------------------------------------------------------------------
echo "==> [5/5] Reiniciando e habilitando o Nginx..."
systemctl restart nginx
systemctl enable  nginx

# ---------------------------------------------------------------------------
# Resumo final
# ---------------------------------------------------------------------------
echo ""
echo "=============================================="
echo " Provisionamento concluído com sucesso!"
echo "=============================================="
echo " Nginx:    $(nginx -v 2>&1)"
echo " Status:   $(systemctl is-active nginx)"
echo " Site:     http://192.168.56.10"
echo " Porta:    http://localhost:8080  (via port forward)"
echo " Arquivos: $SYNCED_DIR"
echo "=============================================="
