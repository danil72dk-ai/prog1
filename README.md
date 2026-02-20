# Reverse Auction Services Marketplace (Flutter + Firebase)

Кроссплатформенное мобильное приложение (iOS/Android) для биржи услуг с логикой обратного аукциона: заказчик публикует заказ, исполнители отправляют ценовые предложения, заказчик выбирает лучшее.

## Реализованный стек
- **Flutter (Dart)** + **Riverpod** + **Material Design 3**.
- **Firebase Auth** (Phone Auth), **Cloud Firestore**, **Firebase Storage**, **Cloud Functions**, **FCM**.

## Структура
- `lib/` — мобильный клиент.
- `functions/` — серверная бизнес-логика и push-уведомления.
- `firestore.rules`, `storage.rules` — правила безопасности.

## Основные сценарии
1. Авторизация по телефону.
2. Первичное создание профиля и ролей (Клиент/Исполнитель).
3. Клиент:
   - список своих заказов;
   - создание заказа с фото (до 5), описанием, категорией, бюджетом;
   - просмотр откликов и принятие предложения.
4. Исполнитель:
   - лента открытых заказов с фильтрацией (категория/локация);
   - отклик с ценой и комментарием;
   - просмотр своих откликов в профиле.
5. Push-уведомления:
   - новый отклик клиенту;
   - принятие/отклонение отклика исполнителю;
   - перевод заказа в In Progress.

## Быстрый старт
1. Установить Flutter и Firebase CLI.
2. Создать Firebase-проект и подключить iOS/Android приложения.
3. Добавить `google-services.json` и `GoogleService-Info.plist` в платформенные папки.
4. В корне проекта:
   ```bash
   flutter pub get
   flutter run
   ```
5. Для функций:
   ```bash
   cd functions
   npm install
   npm run build
   firebase deploy --only functions,firestore:rules,storage
   ```

## Firestore схема
- `users/{uid}`
- `orders/{orderId}`
- `orders/{orderId}/offers/{offerId}`

## Примечания
- Для полноценных production-флоу рекомендуется добавить пагинацию через `startAfterDocument`, аналитику, модерацию и чат внутри заказа.
