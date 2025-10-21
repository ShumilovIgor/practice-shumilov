# practice-shumilov

## Репозиторий для прохождения осенней практики Индид 2025

### Цель
Подготовить базовую инфраструктуру для фронтэнда и бэкэнда (код ещё в разработке) и обеспечить простой локальный запуск.

### Быстрый старт

1. Установка зависимостей для frontend
    ```
    cd frontend
    npm i
    ```

2. Установка зависимостей для backend
    ```
    cd ../backend
    npm i
    ```

### Скрипты для работы (запускать из корня)

1. Запуск:

    ```
    .\scripts\start.ps1
    ```
2. Остановка:

    ```
    .\scripts\stop.ps1
    ```
3. Обновление:

    ```
    .\scripts\update.ps1
    ```
4. Бэкап / Восстановление:

    ```
    .\scripts\backup.ps1
    .\scripts\restore.ps1
    ```

5. Логи / Консоль:

    ```
    .\scripts\logs.ps1 <frontend|backend|postgres|haproxy>
    .\scripts\console.ps1 <frontend|backend|postgres|haproxy>
    ```

### Доступ к сервисам

    - Frontend: http://localhost:4321
    - Backend: http://localhost:1337
    - статистика HAProxy: http://localhost:8404

### База данных

    - PostgreSQL: http://localhost:5432

##### Данные для подлючения
 - Database: "testdb"
 - Username: "admin"
 - Password: "admin"

### Как доставить код на гит

1. Клонирование:
   ```
   git clone git@github.com:<your-username>/practice-shumilov.git
   cd practice-shumilov

2. Переход в ветку develop:
    ```
    git checkout develop
    ```
3. Внесение изменений и коммит:
    ```
    git add . 
    git commit -m "описание"
    ``` 
4. Отправка изменений в ветку develop:
    ```
    git push origin develop
    ```
5. Создание Pull Request для слияния с веткой main