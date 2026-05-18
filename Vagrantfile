# -*- mode: ruby -*-
# vi: set ft=ruby :

Vagrant.configure("2") do |config|

  # Box oficial Ubuntu 20.04 LTS
  config.vm.box = "ubuntu/focal64"
  config.vm.box_version = ">= 20240101.0.0"

  # Nome da máquina virtual
  config.vm.define "nginx-server" do |vm|
    vm.vm.hostname = "nginx-server"
  end

  # Rede privada com IP fixo para acesso via navegador
  config.vm.network "private_network", ip: "192.168.56.10"

  # Redirecionamento de porta (alternativa: acesso via localhost:8080)
  config.vm.network "forwarded_port", guest: 80, host: 8080, host_ip: "127.0.0.1"

  # Sincronização de pastas:
  # A pasta local "./site" no host é mapeada para "/var/www/html" na VM
  config.vm.synced_folder "./site", "/vagrant_data",
    create: true,
    owner: "www-data",
    group: "www-data",
    mount_options: ["dmode=755", "fmode=644"]

  # Configurações do provedor VirtualBox
  config.vm.provider "virtualbox" do |vb|
    vb.name   = "nginx-server"
    vb.memory = "1024"
    vb.cpus   = 1
    vb.gui    = false
  end

  # Provisionamento via shell script
  config.vm.provision "shell", path: "provision.sh"

end
