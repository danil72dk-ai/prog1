import * as admin from 'firebase-admin';
import {onDocumentCreated, onDocumentUpdated} from 'firebase-functions/v2/firestore';

admin.initializeApp();

const db = admin.firestore();

async function notifyUser(uid: string, title: string, body: string, data: Record<string, string>) {
  const userDoc = await db.collection('users').doc(uid).get();
  const token = userDoc.data()?.fcmToken as string | undefined;
  if (!token) return;

  await admin.messaging().send({
    token,
    notification: {title, body},
    data,
  });
}

export const onOfferCreated = onDocumentCreated('orders/{orderId}/offers/{offerId}', async (event) => {
  const offer = event.data?.data();
  if (!offer) return;

  const orderSnap = await db.collection('orders').doc(event.params.orderId).get();
  const order = orderSnap.data();
  if (!order) return;

  const clientId = order.clientId as string;
  await notifyUser(
    clientId,
    'Новый отклик на заказ',
    `Исполнитель предложил ${offer.price} ₽`,
    {orderId: event.params.orderId, type: 'new_offer'},
  );
});

export const onOfferStatusChanged = onDocumentUpdated('orders/{orderId}/offers/{offerId}', async (event) => {
  const before = event.data?.before.data();
  const after = event.data?.after.data();
  if (!before || !after) return;
  if (before.status === after.status) return;

  const specialistId = after.specialistId as string;
  if (after.status === 'accepted') {
    await notifyUser(
      specialistId,
      'Ваш отклик принят',
      'Клиент принял ваше предложение. Заказ в работе.',
      {orderId: event.params.orderId, type: 'offer_accepted'},
    );
  }

  if (after.status === 'rejected') {
    await notifyUser(
      specialistId,
      'Отклик отклонен',
      'Клиент выбрал другого исполнителя.',
      {orderId: event.params.orderId, type: 'offer_rejected'},
    );
  }
});

export const onOrderProgressChanged = onDocumentUpdated('orders/{orderId}', async (event) => {
  const before = event.data?.before.data();
  const after = event.data?.after.data();
  if (!before || !after) return;
  if (before.status === after.status || after.status !== 'inProgress') return;

  const specialistId = after.assignedSpecialistId as string | undefined;
  if (!specialistId) return;

  await notifyUser(
    specialistId,
    'Заказ переведен в работу',
    `Заказ "${after.title}" переведен в статус In Progress`,
    {orderId: event.params.orderId, type: 'order_in_progress'},
  );
});
