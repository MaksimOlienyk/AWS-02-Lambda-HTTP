# 2. Lambda через HTTP API

API Gateway передає `GET /status` до Python Lambda.

Перед запуском потрібні AWS CLI v2, Terraform та авторизований AWS-профіль. Виберіть профіль через `AWS_PROFILE`. Регіон за замовчуванням — `us-east-1`.

```sh
terraform init
terraform apply
```

```sh
curl -fsSi "$(terraform output -raw url)"
```

Очікуваний результат — HTTP 200 і JSON `{"status": "ok"}`. Зробіть знімок термінала з викликом та відповіддю.

## Видалення ресурсів

Після демонстрації виконайте `terraform destroy` у цьому каталозі. Виконуйте команду лише для стану цього навчального проєкту.

## Підтвердження роботи

- [HTTP 200 і відповідь Lambda через curl](evidence/curl.png)
