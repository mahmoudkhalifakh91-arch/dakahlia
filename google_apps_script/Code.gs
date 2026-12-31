// الصق الملف ده في: الشيت > Extensions > Apps Script
const API_KEY = 'AIzaSyBc9vXs1072vyRg04M7WyiyleETx3AGbZ4';
const PROJECT_ID = 'dakahlia-werehouse';
const SHEET_NAME = 'سجل الاستلام';

function doPost(e) {
  try {
    const body = JSON.parse(e.postData.contents);
    if (!isActiveUser(body.idToken)) return reply({ ok: false, error: 'غير مصرح' });
    writeSheet(body.headers, body.rows);
    return reply({ ok: true, count: body.rows.length });
  } catch (err) {
    return reply({ ok: false, error: String(err) });
  }
}

// شغّل الدالة دي مرة واحدة من المحرر للموافقة على الصلاحيات
function authorize() {
  UrlFetchApp.fetch('https://www.google.com');
  SpreadsheetApp.getActive().getName();
}

// يقبل الطلب فقط من مستخدم مسجل ونشط في Firebase
function isActiveUser(idToken) {
  const lookup = UrlFetchApp.fetch(
    'https://identitytoolkit.googleapis.com/v1/accounts:lookup?key=' + API_KEY,
    { method: 'post', contentType: 'application/json',
      payload: JSON.stringify({ idToken: idToken }), muteHttpExceptions: true });
  if (lookup.getResponseCode() !== 200) return false;
  const uid = JSON.parse(lookup.getContentText()).users[0].localId;
  const profile = UrlFetchApp.fetch(
    'https://firestore.googleapis.com/v1/projects/' + PROJECT_ID +
      '/databases/(default)/documents/users/' + uid,
    { headers: { Authorization: 'Bearer ' + idToken }, muteHttpExceptions: true });
  if (profile.getResponseCode() !== 200) return false;
  const fields = JSON.parse(profile.getContentText()).fields;
  return !!(fields.isActive && fields.isActive.booleanValue);
}

function writeSheet(headers, rows) {
  const lock = LockService.getScriptLock();
  lock.waitLock(30000);
  try {
    const ss = SpreadsheetApp.getActive();
    const sheet = ss.getSheetByName(SHEET_NAME) || ss.insertSheet(SHEET_NAME);
    // منع تنفيذ أي نص يبدأ بعلامة معادلة
    const safe = function (v) { return /^[=+@]/.test(v) ? "'" + v : v; };
    const data = [headers].concat(rows).map(function (r) { return r.map(safe); });
    sheet.clearContents();
    const range = sheet.getRange(1, 1, data.length, headers.length);
    range.setNumberFormat('@'); // يحافظ على الأصفار في أول أرقام التليفون والأكواد
    range.setValues(data);
    sheet.setRightToLeft(true);
    sheet.setFrozenRows(1);
    sheet.getRange(1, 1, 1, headers.length).setFontWeight('bold');
  } finally {
    lock.releaseLock();
  }
}

function reply(obj) {
  return ContentService.createTextOutput(JSON.stringify(obj))
    .setMimeType(ContentService.MimeType.JSON);
}
