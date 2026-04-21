# Runbook

## Назначение

Этот документ описывает базовый порядок развертывания и сопровождения `Kubernetes` на сервере `hyper-v2`.

## Начальная установка

1. Проверить ресурсы сервера: CPU, RAM, диск, сеть.
2. Установить `Ubuntu Server`.
3. Скопировать папку проекта на сервер, например в `/opt/k8s-platform`.
4. Выполнить `scripts/bootstrap-node.sh` от `root`.
5. Выполнить:

```bash
kubeadm init --config /opt/k8s-platform/bootstrap/kubeadm-config.yaml
```

6. Настроить `kubectl` для операционного пользователя:

```bash
mkdir -p $HOME/.kube
sudo cp /etc/kubernetes/admin.conf $HOME/.kube/config
sudo chown "$(id -u)":"$(id -g)" $HOME/.kube/config
```

7. Применить `CNI`.
8. Проверить, что node стал `Ready`.
9. Применить manifests базовой платформы и тестового приложения.

## Базовые команды

```bash
kubectl get nodes -o wide
kubectl get pods -A
kubectl get svc -A
kubectl get ingress -A
kubectl describe node hyper-v2
```

## Операционные задачи

- проверять состояние `containerd` и `kubelet`;
- проверять доступность ingress;
- контролировать свободный диск и память;
- отслеживать pending/crashloop pod'ы;
- фиксировать изменения manifests через backup перед обновлениями.

## Плановая перезагрузка сервера

1. Проверить, что нет активных изменений в кластере.
2. Снять backup через `scripts/backup-manifests.sh`.
3. При необходимости зафиксировать текущий статус pod'ов.
4. Выполнить reboot сервера.
5. После старта проверить:

```bash
systemctl status containerd
systemctl status kubelet
kubectl get nodes
kubectl get pods -A
```

## Аварийная диагностика

- `kubectl get events -A --sort-by=.lastTimestamp`
- `journalctl -u kubelet -n 200`
- `journalctl -u containerd -n 200`
- `kubectl describe pod <pod-name> -n <namespace>`
- `kubectl logs <pod-name> -n <namespace>`
