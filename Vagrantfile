# -*- mode: ruby -*-
# vi: set ft=ruby :

Vagrant.configure("2") do |config|
  config.vm.synced_folder '.', '/vagrant', disabled: true

  config.vm.define "win2k8" do |win2k8|
    win2k8.vm.box = "rapid7/metasploitable3-win2k8"
    win2k8.vm.hostname = "metasploitable3-win2k8"
    win2k8.vm.communicator = "winrm"
    win2k8.winrm.username = "vagrant"
    win2k8.winrm.password = "vagrant"
    win2k8.winrm.retry_limit = 120
    win2k8.winrm.retry_delay = 10
    win2k8.winrm.host = "127.0.0.1"
    win2k8.winrm.port = 55985

    win2k8.vm.network "forwarded_port", guest: 5985,  host: 55985, host_ip: "127.0.0.1", id: "winrm"
    win2k8.vm.network "forwarded_port", guest: 21,    host: 2021,  host_ip: "127.0.0.1", id: "ftp"
    win2k8.vm.network "forwarded_port", guest: 22,    host: 2022,  host_ip: "127.0.0.1", id: "ssh"
    win2k8.vm.network "forwarded_port", guest: 23,    host: 2023,  host_ip: "127.0.0.1", id: "telnet"
    win2k8.vm.network "forwarded_port", guest: 25,    host: 2025,  host_ip: "127.0.0.1", id: "smtp"
    win2k8.vm.network "forwarded_port", guest: 80,    host: 8080,  host_ip: "127.0.0.1", id: "http"
    win2k8.vm.network "forwarded_port", guest: 445,   host: 1445,  host_ip: "127.0.0.1", id: "smb"
    win2k8.vm.network "forwarded_port", guest: 3306,  host: 13306, host_ip: "127.0.0.1", id: "mysql"
    win2k8.vm.network "forwarded_port", guest: 3389,  host: 13389, host_ip: "127.0.0.1", id: "rdp"
    win2k8.vm.network "forwarded_port", guest: 4848,  host: 14848, host_ip: "127.0.0.1", id: "glassfish"
    win2k8.vm.network "forwarded_port", guest: 8080,  host: 18080, host_ip: "127.0.0.1", id: "http-alt"
    win2k8.vm.network "forwarded_port", guest: 8180,  host: 18180, host_ip: "127.0.0.1", id: "jenkins"
    win2k8.vm.network "forwarded_port", guest: 8400,  host: 18400, host_ip: "127.0.0.1", id: "manageengine"
    win2k8.vm.network "forwarded_port", guest: 9200,  host: 19200, host_ip: "127.0.0.1", id: "elasticsearch"

    win2k8.vm.network "private_network", ip: "192.168.56.10", netmask: "255.255.255.0"

    win2k8.vm.provider "virtualbox" do |v|
      v.name = "Metasploitable3-win2k8"
      v.gui = true
      v.memory = 4096
      v.cpus = 2
    end

    case ENV['MS3_DIFFICULTY']
      when 'easy'
        win2k8.vm.provision :shell, inline: "C:\\startup\\disable_firewall.bat"
      else
        win2k8.vm.provision :shell, inline: "C:\\startup\\enable_firewall.bat"
        win2k8.vm.provision :shell, inline: "C:\\startup\\configure_firewall.bat"
    end

    win2k8.vm.provision :shell, inline: "C:\\startup\\install_share_autorun.bat"
    win2k8.vm.provision :shell, inline: "C:\\startup\\setup_linux_share.bat"
    win2k8.vm.provision :shell, inline: "rm C:\\startup\\*"
  end
end
