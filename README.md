# vagrant-shell-script-nginx

> Máquina virtual provisionada com Vagrant + VirtualBox, executando Nginx para hospedar o site de exemplo da API **ViaCEP (jQuery)** — com sincronização de pastas entre o host e a VM.

---

## Índice

1. [Descrição](#descrição)
2. [Pré-requisitos](#pré-requisitos)
3. [Estrutura do Projeto](#estrutura-do-projeto)
4. [Passos para Subir a VM](#passos-para-subir-a-vm)
5. [Provisionamento](#provisionamento)
6. [Acessando o Site](#acessando-o-site)
7. [Sincronização de Pastas](#sincronização-de-pastas)
8. [Comandos Úteis do Vagrant](#comandos-úteis-do-vagrant)
9. [Referências](#referências)

---

## Descrição

Este projeto demonstra o uso do **Vagrant** para criar e provisionar automaticamente uma máquina virtual Ubuntu 20.04 (Focal Fossa) com:

- **Nginx** instalado e configurado como servidor web.
- O site de exemplo da **API ViaCEP** (consulta de endereço por CEP via jQuery) copiado e servido pelo Nginx.
- **Sincronização de pastas** entre o diretório `./site` no host e `/vagrant_data` na VM, permitindo editar o conteúdo do site diretamente pelo host sem precisar acessar a VM.

**Objetivo:** praticar Vagrant, provisionamento via shell script, automação de servidor Nginx e sincronização de arquivos entre host e máquina virtual.

---

## Pré-requisitos

Antes de começar, instale as ferramentas abaixo no seu sistema:

| Ferramenta | Versão mínima | Link |
|---|---|---|
| [VirtualBox](https://www.virtualbox.org/) | 6.1+ | https://www.virtualbox.org/wiki/Downloads |
| [Vagrant](https://www.vagrantup.com/) | 2.3+ | https://developer.hashicorp.com/vagrant/downloads |
| Git | 2.x | https://git-scm.com/ |

Verifique as instalações:

```bash
vagrant --version
vboxmanage --version
```

---

## Estrutura do Projeto

```
vagrant-shell-script-nginx/
├── Vagrantfile        # Define a VM: box, rede, pastas sincronizadas e provisionamento
├── provision.sh       # Shell script: instala Nginx, baixa o site e configura o servidor
├── site/              # Pasta sincronizada com /vagrant_data na VM (raiz do Nginx)
│   └── index.html     # Criado automaticamente pelo provision.sh
└── README.md          # Este arquivo
```

> A pasta `site/` é criada automaticamente pelo Vagrant na primeira execução caso não exista.

---

## Passos para Subir a VM

### 1. Clone o repositório

```bash
git clone https://github.com/<seu-usuario>/vagrant-shell-script-nginx.git
cd vagrant-shell-script-nginx
```

### 2. Suba a máquina virtual

```bash
vagrant up
```

O comando `vagrant up`:
1. Baixa a box `ubuntu/focal64` (somente na primeira vez, ~600 MB).
2. Cria a VM no VirtualBox com 1 GB de RAM.
3. Configura a rede privada (`192.168.56.10`) e o redirecionamento de porta (`localhost:8080 → VM:80`).
4. Monta a pasta sincronizada `./site` ↔ `/vagrant_data`.
5. Executa o `provision.sh` automaticamente.

---

## Provisionamento

O arquivo `provision.sh` realiza as seguintes etapas automaticamente:

| Etapa | Ação |
|---|---|
| 1 | `apt-get update` — atualiza a lista de pacotes |
| 2 | Instala `nginx`, `wget` e `curl` |
| 3 | Baixa o site de exemplo do ViaCEP (`https://viacep.com.br/exemplo/jquery/`) para `/vagrant_data` com `wget --mirror` |
| 4 | Escreve a configuração do Nginx em `/etc/nginx/sites-available/default` apontando a raiz para `/vagrant_data` |
| 5 | Reinicia o Nginx e o habilita para iniciar com o sistema (`systemctl enable nginx`) |

**Trecho principal da configuração do Nginx gerada:**

```nginx
server {
    listen 80 default_server;
    root /vagrant_data;
    index index.html index.htm;
    server_name _;
    location / {
        try_files $uri $uri/ =404;
    }
}
```

---

## Acessando o Site

Após `vagrant up` concluir, acesse o site de **duas formas**:

### Opção 1 — IP privado da VM (recomendado)

Abra o navegador e acesse:

```
http://192.168.56.10
```

### Opção 2 — Port Forwarding (localhost)

Se o IP privado não funcionar (comum no Windows/macOS com certas versões do VirtualBox), use:

```
http://localhost:8080
```

Você verá a página de consulta de CEP do ViaCEP com jQuery. Digite qualquer CEP brasileiro válido (ex.: `01310-100`) e clique em **Buscar** para testar a integração com a API.

---

## Sincronização de Pastas

| Host (sua máquina) | VM (máquina virtual) |
|---|---|
| `./site/` | `/vagrant_data/` |

O Nginx serve os arquivos diretamente de `/vagrant_data`. Como essa pasta é **sincronizada em tempo real** com `./site/` no host, qualquer alteração feita no host reflete imediatamente na VM — sem precisar fazer SSH ou reiniciar o servidor.

### Como editar o site

1. Edite ou substitua os arquivos dentro de `./site/` usando o editor de sua preferência no host.
2. Recarregue o navegador (`F5`) — o Nginx já serve a versão atualizada.

**Exemplo:**

```bash
# No host, edite o arquivo principal do site
nano site/index.html
# Salve e recarregue http://192.168.56.10 no navegador
```

---

## Comandos Úteis do Vagrant

```bash
# Subir a VM (e provisionar na primeira vez)
vagrant up

# Verificar status da VM
vagrant status

# Acessar a VM via SSH
vagrant ssh

# Reprovisionar a VM (rodar provision.sh novamente)
vagrant provision

# Pausar / Retomar
vagrant suspend
vagrant resume

# Desligar a VM
vagrant halt

# Destruir a VM (apaga tudo, mas mantém os arquivos do host)
vagrant destroy -f
```

---

## Referências

- [Vagrant Documentation](https://developer.hashicorp.com/vagrant/docs)
- [Nginx Documentation](https://nginx.org/en/docs/)
- [API ViaCEP](https://viacep.com.br)
- [Ubuntu Focal64 Box](https://app.vagrantup.com/ubuntu/boxes/focal64)
