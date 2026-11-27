# -*- mode: ruby -*-
# vi: set ft=ruby :
# ============================================================
# Vagrantfile — Creación Automatizada de Clúster de Máquinas Virtuales
# Topología:
#   - cansat-master (192.168.56.10): Nodo Maestro (Nginx LB + Docker Swarm/K3s + SFTP)
#   - cansat-worker1 (192.168.56.11): Nodo Worker 1 (Réplica Decodificación Telemetría)
# Aprovisionamiento automático con Ansible.
# ============================================================

Vagrant.configure("2") do |config|
  config.vm.box = "ubuntu/jammy64"

  # 1. Nodo Maestro de la Estación Terrena
  config.vm.define "cansat-master" do |master|
    master.vm.hostname = "cansat-master"
    master.vm.network "private_network", ip: "192.168.56.10"
    master.vm.network "forwarded_port", guest: 80, host: 8080, auto_correct: true
    master.vm.network "forwarded_port", guest: 8000, host: 8000, auto_correct: true
    master.vm.network "forwarded_port", guest: 2222, host: 2222, auto_correct: true

    master.vm.provider "virtualbox" do |vb|
      vb.name = "SIMURG_CanSat_Master"
      vb.memory = "2048"
      vb.cpus = 2
    end

    master.vm.provision "ansible" do |ansible|
      ansible.playbook = "ansible/playbook.yml"
    end
  end

  # 2. Nodo Worker para Replicación y Balanceo
  config.vm.define "cansat-worker1" do |worker|
    worker.vm.hostname = "cansat-worker1"
    worker.vm.network "private_network", ip: "192.168.56.11"

    worker.vm.provider "virtualbox" do |vb|
      vb.name = "SIMURG_CanSat_Worker1"
      vb.memory = "1536"
      vb.cpus = 2
    end

    worker.vm.provision "ansible" do |ansible|
      ansible.playbook = "ansible/playbook.yml"
    end
  end
end
