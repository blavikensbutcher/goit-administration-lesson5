# Lesson 5 · AWS-інфраструктура з Terraform

Проєкт розгортає спільний стейт Terraform, мережу VPC і приватний репозиторій ECR у корпоративному акаунті GoIT `703697786238` у регіоні `us-east-1`.

| Файл або модуль | Призначення |
| --- | --- |
| `main.tf` | Налаштовує AWS-провайдер і підключає три модулі. |
| `backend.tf` | Зберігає зашифрований стейт за ключем `lesson-5/terraform.tfstate` у S3 та блокує паралельні операції через DynamoDB. |
| `variables.tf`, `versions.tf`, `outputs.tf` | Оголошують назву бакета, суфікс студента, версії Terraform і провайдера та спільні вихідні значення. |
| `modules/s3-backend/` | Створює приватний S3-бакет з версіюванням і таблицю `terraform-locks-<суфікс>` з рядковим ключем `LockID`. Повертає URI бакета та ім’я таблиці. |
| `modules/vpc/` | Створює VPC `10.0.0.0/16` і по одній публічній і приватній підмережі в кожній із зон `us-east-1a`, `us-east-1b`, `us-east-1c`. Публічні підмережі маршрутизують інтернет-трафік через Internet Gateway. Приватні підмережі використовують один спільний NAT Gateway з Elastic IP у зоні `us-east-1a`. |
| `modules/ecr/` | Створює приватний репозиторій `lesson-5-ecr-<суфікс>`, вмикає сканування після завантаження образів і додає політику push/pull для IAM-користувача, який запускає Terraform. Повертає URL репозиторію. |

Спільний NAT Gateway є платним ресурсом. Вихід в інтернет з усіх приватних підмереж залежить від його зони доступності.

## Вимоги для розгортання в AWS

- Terraform 1.13–1.17. Блокування через DynamoDB застаріле в Terraform і використовується за умовою завдання. [Документація S3 backend](https://developer.hashicorp.com/terraform/language/backend/s3)
- AWS-облікові дані з правами на створення, керування і видалення ресурсів S3, DynamoDB, VPC та ECR у `us-east-1`. Для роботи бекенду також потрібні `s3:ListBucket`, `s3:GetObject`, `s3:PutObject` і дозволи `dynamodb:DescribeTable`, `dynamodb:GetItem`, `dynamodb:PutItem`, `dynamodb:DeleteItem` на таблицю блокування. [Вимоги до дозволів бекенду](https://developer.hashicorp.com/terraform/language/backend/s3#permissions-required)
- Глобально унікальна назва S3-бакета та персональний суфікс, щоб уникнути збігів імен DynamoDB і ECR з ресурсами інших студентів.
- Сесія IAM-користувача GoIT з MFA. Після першого налаштування MFA вийдіть з консолі та зайдіть знову. Запускайте Terraform у CloudShell. Цей проєкт не створює IAM-ролей, користувачів чи IAM-політик. Політика ECR належить самому репозиторію.

## Перший запуск через AWS Console

1. У вебконсолі AWS оберіть регіон **US East (N. Virginia)** (`us-east-1`) і відкрийте **CloudShell** кнопкою `>_` у верхній панелі. CloudShell отримує тимчасові облікові дані вашої сесії, якщо ваш IAM-користувач має дозвіл `cloudshell:PutCredentials`. Для наведених нижче кроків достатньо команд Terraform. [Документація CloudShell](https://docs.aws.amazon.com/cloudshell/latest/userguide/sec-auth-with-identities.html)
2. На комп’ютері в папці проєкту запакуйте конфігурацію командою `tar -czf /tmp/lesson-5.tar.gz *.tf modules/`. У CloudShell виберіть **Actions → Upload file** і завантажте цей архів. [Завантаження файлів у CloudShell](https://docs.aws.amazon.com/cloudshell/latest/userguide/getting-started.html)
3. У CloudShell виконайте команди нижче. Якщо команда `terraform version` не знаходить Terraform, встановіть версію 1.13–1.17 для Linux із сайту HashiCorp. Архітектуру CloudShell покаже `uname -m`. [Завантаження Terraform](https://developer.hashicorp.com/terraform/install)

```sh
mkdir -p ~/lesson-5
tar -xzf ~/lesson-5.tar.gz -C ~/lesson-5
cd ~/lesson-5
terraform version
export TF_VAR_student_slug=your-unique-student-slug
export TF_VAR_state_bucket_name=your-unique-lesson-5-state-bucket
```

Замініть обидва приклади власними значеннями. Суфікс має містити від 3 до 32 малих латинських літер, цифр або дефісів і починатися та закінчуватися літерою чи цифрою. Якщо доступ заборонений одразу в багатьох сервісах, перевірте MFA й повторний вхід. Для інших помилок `AccessDenied` надішліть ментору в Slack скриншот із повним текстом.

Поки бакета й таблиці немає, тимчасово вимкніть конфігурацію S3 backend і створіть лише ці ресурси з локальним стейтом.

```sh
mv backend.tf backend.tf.disabled
terraform init
terraform apply -target=module.s3_backend
```

Після успішного створення ресурсів AWS рекомендує зачекати 15 хвилин після першого ввімкнення версіювання перед записом об’єктів. Потім поверніть конфігурацію бекенду і підтвердьте перенесення стейту, коли Terraform запитає. [Документація S3 Versioning](https://docs.aws.amazon.com/AmazonS3/latest/userguide/manage-versioning-examples.html)

```sh
mv backend.tf.disabled backend.tf
terraform init -migrate-state \
  -backend-config="bucket=${TF_VAR_state_bucket_name}" \
  -backend-config="dynamodb_table=terraform-locks-${TF_VAR_student_slug}"
terraform plan
terraform apply
terraform output
```

В іншій копії проєкту задайте ті самі `TF_VAR_state_bucket_name` і `TF_VAR_student_slug` та виконайте `terraform init` з обома параметрами `-backend-config` із прикладу, без `-migrate-state`.

Для автентифікації Docker в ECR IAM-роль або користувач має отримати `ecr:GetAuthorizationToken` через IAM-політику. [Документація політик ECR](https://docs.aws.amazon.com/AmazonECR/latest/userguide/repository-policies.html)

## Результат розгортання

![Результат розгортання Terraform в AWS](./result.png)

## Повне видалення

Після здачі та скриншотів видаліть ресурси, які не потрібно залишати. Використовуйте ті самі значення `TF_VAR_state_bucket_name` і `TF_VAR_student_slug`, що й при розгортанні. Зупиніть інші запуски Terraform, спорожніть ECR-репозиторій, якщо в ньому є образи, і збережіть резервну копію поточного стейту в захищеному місці. Якщо після першого запуску в корені лишився локальний `terraform.tfstate`, перемістіть його в захищене місце, щоб Terraform міг записати актуальний стейт під час зворотної міграції.

```sh
mv backend.tf backend.tf.disabled
terraform init -migrate-state
terraform state list
```

Підтвердьте перенесення і переконайтеся, що локальний список містить ресурси всіх трьох модулів. У консолі S3 спорожніть бакет стейту разом з усіма версіями об’єктів і маркерами видалення. Потім видаліть усі ресурси та поверніть конфігурацію бекенду.

```sh
terraform destroy
mv backend.tf.disabled backend.tf
```
