Vagrant.configure("2") do |config|
  config.hostmanager.enabled = true 
  config.hostmanager.manage_host = true
  config.hostmanager.manage_guest = true

  config.vm.box = "ubuntu/jammy64"

  config.vm.define "dev-server" do |dev|
    dev.vm.hostname = "dev-server"
    dev.vm.network "private_network", ip: "192.168.56.10"
    dev.vm.network "public_network"
    # dev.vm.provision "shell", path: "devsetup.sh"

    dev.vm.provider "virtualbox" do |vb|
      vb.name = "dev-server-vm"
      vb.cpus = 1
      vb.memory = 3072
    end
  end

  config.vm.define "gitlab-server" do |gitlab|
    gitlab.vm.hostname = "gitlab-server"
    gitlab.vm.network "private_network", ip: "192.168.56.11"
    gitlab.vm.network "public_network"
    gitlab.hostmanager.aliases = %w(git.nora.tech)
    # gitlab.vm.provision "shell", path: "gitsetup.sh"

    gitlab.vm.provider "virtualbox" do |vb|
      vb.name = "gitlab-server-vm"
      vb.cpus = 1
      vb.memory = 4096
    end
  end

  config.vm.define "db-server" do |db|
    db.vm.hostname = "db-server"
    db.vm.network "private_network", ip: "192.168.56.12"
    db.vm.network "public_network"
    # db.vm.provision "shell", path: "dbsetup.sh"

    db.vm.provider "virtualbox" do |vb|
      vb.name = "db-server-vm"
      vb.cpus = 1
      vb.memory = 2048
    end
  end

  config.vm.define "jenkins-server" do |jenkins|
    jenkins.vm.hostname = "jenkins-server"
    jenkins.vm.network "private_network", ip: "192.168.56.13"
    jenkins.vm.network "public_network"
    # jenkins.hostmanager.aliases = %w(jenkins.nora.tech)
    
    jenkins.vm.provider "virtualbox" do |vb|
      vb.name = "jenkins-server-vm"
      vb.cpus = 1
      vb.memory = 2048
    end
  end

  config.vm.define "zabbix-server" do |zabbix|
    zabbix.vm.hostname = "zabbix-server"
    zabbix.vm.network "private_network", ip: "192.168.56.14"
    zabbix.vm.network "public_network"
    # zabbix.hostmanager.aliases = %w(zabbix.nora.tech)

    zabbix.vm.provider "virtualbox" do |vb|
      vb.name = "zabbix-server-vm"
      vb.cpus = 1
      vb.memory = 2048
    end
  end

  # --- vProfile Deployment Servers ---
  config.vm.define "vprofile-lb" do |lb|
    lb.vm.hostname = "vprofile-lb"
    lb.vm.network "private_network", ip: "192.168.56.20"
    lb.vm.network "public_network"
    lb.hostmanager.aliases = %w(vprofile.nora.tech)
    lb.vm.provision "shell", path: "setup_lb.sh"

    lb.vm.provider "virtualbox" do |vb|
      vb.name = "vprofile-lb-vm"
      vb.cpus = 1
      vb.memory = 1024
    end
  end

  config.vm.define "vprofile-app01" do |app1|
    app1.vm.hostname = "vprofile-app01"
    app1.vm.network "private_network", ip: "192.168.56.21"
    app1.vm.network "public_network"
    app1.vm.provision "shell", path: "setup_app.sh"

    app1.vm.provider "virtualbox" do |vb|
      vb.name = "vprofile-app01-vm"
      vb.cpus = 1
      vb.memory = 1024
    end
  end

  config.vm.define "vprofile-app02" do |app2|
    app2.vm.hostname = "vprofile-app02"
    app2.vm.network "private_network", ip: "192.168.56.22"
    app2.vm.network "public_network"
    app2.vm.provision "shell", path: "setup_app.sh"

    app2.vm.provider "virtualbox" do |vb|
      vb.name = "vprofile-app02-vm"
      vb.cpus = 1
      vb.memory = 1024
    end
  end

  config.vm.define "vprofile-db" do |db|
    db.vm.hostname = "vprofile-db"
    db.vm.network "private_network", ip: "192.168.56.23"
    db.vm.network "public_network"
    db.vm.provision "shell", path: "setup_db.sh"

    db.vm.provider "virtualbox" do |vb|
      vb.name = "vprofile-db-vm"
      vb.cpus = 1
      vb.memory = 1024
    end
  end

  config.vm.define "vprofile-mc" do |mc|
    mc.vm.hostname = "vprofile-mc"
    mc.vm.network "private_network", ip: "192.168.56.24"
    mc.vm.network "public_network"
    mc.vm.provision "shell", path: "setup_mc.sh"

    mc.vm.provider "virtualbox" do |vb|
      vb.name = "vprofile-mc-vm"
      vb.cpus = 1
      vb.memory = 1024
    end
  end

  config.vm.define "vprofile-rmq" do |rmq|
    rmq.vm.hostname = "vprofile-rmq"
    rmq.vm.network "private_network", ip: "192.168.56.25"
    rmq.vm.network "public_network"
    rmq.vm.provision "shell", path: "setup_rmq.sh"

    rmq.vm.provider "virtualbox" do |vb|
      vb.name = "vprofile-rmq-vm"
      vb.cpus = 1
      vb.memory = 1024
    end
  end
end
