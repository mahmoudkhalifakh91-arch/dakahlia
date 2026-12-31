// الصق الملف ده في: الشيت > Extensions > Apps Script
const API_KEY = 'AIzaSyBc9vXs1072vyRg04M7WyiyleETx3AGbZ4';
const PROJECT_ID = 'dakahlia-werehouse';
const SHEET_NAME = 'سجل الاستلام';
const ITEMS_FILE_ID = '1Irzq9j8EN9rlBynAYZnJGp65thr__t6008L5jmewsE8';
const ITEMS_SHEET = 'تقرير الخامات';
// أسماء أعمدة الأصناف في التقرير (لو فيه عمود اسمه JD بيتاخد منه كود JD)
const DRIVE_HEADER = 'كود وهمى';
const JD_HEADER = 'كود الصنف';
const NAME_HEADER = 'اسم الصنف';

function doPost(e) {
  try {
    const body = JSON.parse(e.postData.contents);
    if (!isActiveUser(body.idToken)) return reply({ ok: false, error: 'غير مصرح' });
    if (body.action === 'items') return reply({ ok: true, items: readItems() });
    writeSheet(body.headers, body.rows);
    return reply({ ok: true, count: body.rows.length });
  } catch (err) {
    return reply({ ok: false, error: String(err) });
  }
}

// شغّل الدالة دي مرة واحدة من المحرر للموافقة على الصلاحيات
function authorize() {
  UrlFetchApp.fetch('https://www.google.com');
  Logger.log('عدد الأصناف: ' + readItems().length);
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

// يتجاهل المسافات والتطويل والهمزات عند مقارنة العناوين
function norm(v) {
  return String(v).replace(/[\s\u0640]/g, '').replace(/[أإآ]/g, 'ا').replace(/ى/g, 'ي').toUpperCase();
}

// يرجع [كود درايف, كود JD, اسم الصنف] لكل خامة
function readItems() {
  const sheet = SpreadsheetApp.openById(ITEMS_FILE_ID).getSheets()
    .filter(function (s) { return norm(s.getName()) === norm(ITEMS_SHEET); })[0];
  if (!sheet) throw new Error('شيت تقرير الخامات غير موجود');
  const values = sheet.getDataRange().getDisplayValues();
  for (let h = 0; h < Math.min(values.length, 30); h++) {
    const head = values[h].map(norm);
    const name = head.indexOf(norm(NAME_HEADER));
    if (name < 0) continue;
    let drive = head.indexOf(norm(DRIVE_HEADER));
    let jd = head.indexOf(norm(JD_HEADER));
    const realJd = head.findIndex(function (c) { return c.indexOf('JD') >= 0; });
    if (realJd >= 0) { drive = jd; jd = realJd; }
    const clean = function (v) { v = String(v || '').trim(); return v === '-' || v.charAt(0) === '#' ? '' : v; };
    return values.slice(h + 1)
      .map(function (r) { return [clean(r[drive]), clean(r[jd]), clean(r[name])]; })
      .filter(function (r) { return r[2] && (r[0] || r[1]); });
  }
  throw new Error('عنوان "اسم الصنف" غير موجود في التقرير');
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
