# Практическая работа №13. Сборка образа с Packer

Выполнил: Антон Доросев

Группа: БПМИН231С

Работу выполнил в Yandex Cloud.

## Выполнение

1. Собрал образ Ubuntu с Flask и Nginx через Packer и Ansible: `fd8ulkucb7qrl015hscm` ([вывод сборки](evidence/01-build-success-user-output.txt), [состояние образа](evidence/01-image-ready.png)).
2. Создал из этого образа ВМ `lab13-dorosev` вторым сценарием Ansible ([создание](evidence/02-deploy-create.png), [проверка образа ВМ](evidence/02-deploy-result.png)).
3. Получил HTTP 200 и страницу приложения с моим именем по адресу `http://89.169.136.25/` ([проверка](evidence/03-http.png)).
4. Запустил сценарий повторно: новая ВМ не создавалась, ошибок и изменений не было ([проверка](evidence/04-repeat-result.png)).
5. Перезагрузил ВМ и снова получил ответ приложения ([проверка](evidence/05-reboot-result.png)).

Полный журнал успешной сборки не сохранял; в репозитории есть фрагмент вывода и снимок состояния образа.

## Как повторить

Нужны Packer, Python, OpenSSH и настроенная утилита `yc`. Команды выполняются из каталога проекта.

Подготовьте Ansible и ключи; если ключи уже есть, повторно их не создавайте:

```bash
python3 -m venv .venv
source .venv/bin/activate
python -m pip install 'ansible-core>=2.19,<2.20'
mkdir -p .local
ssh-keygen -t rsa -b 3072 -m PEM -N '' -f .local/packer_rsa
ssh-keygen -t ed25519 -f .local/lab13_ed25519
```

Если ключ Ed25519 защищён парольной фразой, загрузите его в SSH-агент: `ssh-add .local/lab13_ed25519`.

Запишите идентификаторы каталога и подсети, а также зону подсети в `local.auto.pkrvars.hcl`:

```hcl
folder_id = "ID_КАТАЛОГА"
subnet_id = "ID_ПОДСЕТИ"
zone      = "ru-central1-a"
```

Соберите образ и сохраните выведенный Packer идентификатор:

```bash
packer init .
packer validate .
export YC_TOKEN="$(yc iam create-token --no-user-output)"
packer build .
unset YC_TOKEN
```

Скопируйте `variables.example.yml` в `variables.yml`, укажите в нём свой каталог, подсеть, её зону и идентификатор образа, затем запустите ВМ:

```bash
cp variables.example.yml variables.yml
ansible-playbook -i inventory.ini deploy.yml
```

Проверьте страницу по адресу из вывода сценария, повторный запуск и работу после перезагрузки:

```bash
curl -i --max-time 10 http://IP_ВМ/
ansible-playbook -i inventory.ini deploy.yml
ansible-playbook -i inventory.ini deploy.yml -e verify_reboot=true
```
