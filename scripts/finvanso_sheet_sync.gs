/**
 * Finvanso ↔ Google Sheets Sync
 * ------------------------------------------------------------------
 * Tempel seluruh file ini ke Apps Script (Extensions → Apps Script)
 * pada Google Sheet Anda, lalu Deploy sebagai Web App.
 *
 * Deploy: Deploy → New deployment → type "Web app"
 *   - Execute as: Me
 *   - Who has access: Anyone
 * Copy "Web app URL" ke finvanso (Sync Settings), token di bawah harus sama.
 */

// GANTI dengan token rahasia Anda (samakan dengan yang di aplikasi finvanso).
const SECRET = 'ubah-token-ini-jadi-rahasia';

// Target & batas rugi harian (untuk kolom Rekap Harian). Samakan dengan app.
const DAILY_TARGET = 500000;
const MAX_DAILY_LOSS = 500000;

const SHEET_NAME = 'Jurnal';
const RECAP_SHEET = 'Rekap Harian';

// Urutan kolom mesin (key JSON dari app) dan label ramah untuk header.
const FIELDS = [
  'id', 'entryDate', 'pair', 'tradeType', 'session', 'timeframe', 'trendH1',
  'setup', 'entryPrice', 'stopLoss', 'takeProfit', 'exitPrice', 'lotSize',
  'riskPercent', 'status', 'profitLoss', 'floatingMax', 'exitDate', 'emotion',
  'newsImpact', 'strategy', 'entryReason', 'mistake', 'notes', 'screenshot',
  'updatedAt', 'deleted'
];

const HEADERS = [
  'ID', 'Tanggal & Jam', 'Pair', 'Buy/Sell', 'Session', 'Timeframe', 'Trend H1',
  'Setup', 'Entry Price', 'Stop Loss', 'Take Profit', 'Exit Price', 'Lot Size',
  'Risk %', 'Status', 'Profit/Loss', 'Floating Max', 'Exit Date', 'Emosi',
  'News Impact', 'Strategi', 'Alasan Entry', 'Kesalahan', 'Catatan', 'Screenshot',
  'Updated At', 'Deleted'
];

function doGet(e) {
  if (!e || e.parameter.token !== SECRET) return _json({ error: 'unauthorized' });
  return _json({ entries: _readAll() });
}

function doPost(e) {
  var body;
  try {
    body = JSON.parse(e.postData.contents);
  } catch (err) {
    return _json({ error: 'invalid json' });
  }
  if (!body || body.token !== SECRET) return _json({ error: 'unauthorized' });

  if (body.action === 'upsert') {
    _upsert(body.entries || []);
    _rebuildRecap();
    return _json({ ok: true, entries: _readAll() });
  }
  return _json({ error: 'unknown action' });
}

function _sheet() {
  var ss = SpreadsheetApp.getActiveSpreadsheet();
  var sheet = ss.getSheetByName(SHEET_NAME);
  if (!sheet) {
    sheet = ss.insertSheet(SHEET_NAME);
  }
  if (sheet.getLastRow() === 0) {
    sheet.appendRow(HEADERS);
    sheet.setFrozenRows(1);
  }
  return sheet;
}

function _readAll() {
  var sheet = _sheet();
  var lastRow = sheet.getLastRow();
  if (lastRow < 2) return [];
  var values = sheet.getRange(2, 1, lastRow - 1, FIELDS.length).getValues();
  var out = [];
  for (var r = 0; r < values.length; r++) {
    var row = values[r];
    if (!row[0]) continue; // skip empty id
    var obj = {};
    for (var c = 0; c < FIELDS.length; c++) {
      var key = FIELDS[c];
      var val = row[c];
      if (val === '' || val === null) {
        obj[key] = null;
      } else if (key === 'deleted') {
        obj[key] = (val === true || val === 'true' || val === 'TRUE');
      } else if (val instanceof Date) {
        obj[key] = val.toISOString();
      } else {
        obj[key] = val;
      }
    }
    out.push(obj);
  }
  return out;
}

function _upsert(entries) {
  var sheet = _sheet();
  var lastRow = sheet.getLastRow();
  var idColIndex = 0;

  // Build id -> rowNumber map
  var idToRow = {};
  if (lastRow >= 2) {
    var ids = sheet.getRange(2, 1, lastRow - 1, 1).getValues();
    for (var i = 0; i < ids.length; i++) {
      var id = ids[i][0];
      if (id !== '' && id !== null) idToRow[String(id)] = i + 2;
    }
  }

  for (var e = 0; e < entries.length; e++) {
    var entry = entries[e];
    var rowValues = FIELDS.map(function (f) {
      var v = entry[f];
      return (v === undefined || v === null) ? '' : v;
    });
    var existingRow = idToRow[String(entry.id)];
    if (existingRow) {
      sheet.getRange(existingRow, 1, 1, FIELDS.length).setValues([rowValues]);
    } else {
      sheet.appendRow(rowValues);
      idToRow[String(entry.id)] = sheet.getLastRow();
    }
  }
}

/** Rebuild "Rekap Harian": agregasi per tanggal dari sheet Jurnal. */
function _rebuildRecap() {
  var ss = SpreadsheetApp.getActiveSpreadsheet();
  var recap = ss.getSheetByName(RECAP_SHEET);
  if (!recap) recap = ss.insertSheet(RECAP_SHEET);
  recap.clear();

  var header = ['Tanggal', 'Hari', 'Jumlah Entry', 'Win', 'Loss', 'BE',
    'Win Rate', 'Profit Harian', 'Target', 'Target Hit?', 'Max Loss?', 'Floating Max'];
  recap.appendRow(header);
  recap.setFrozenRows(1);

  var entries = _readAll().filter(function (x) { return !x.deleted; });
  var byDay = {};
  var dayNames = ['Minggu', 'Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu'];

  for (var i = 0; i < entries.length; i++) {
    var en = entries[i];
    if (!en.entryDate) continue;
    var d = new Date(en.entryDate);
    var key = Utilities.formatDate(d, Session.getScriptTimeZone(), 'yyyy-MM-dd');
    if (!byDay[key]) {
      byDay[key] = { date: d, items: [] };
    }
    byDay[key].items.push(en);
  }

  var keys = Object.keys(byDay).sort().reverse();
  for (var k = 0; k < keys.length; k++) {
    var group = byDay[keys[k]];
    var items = group.items;
    var wins = 0, losses = 0, be = 0, profit = 0, floatMax = 0;
    for (var j = 0; j < items.length; j++) {
      var it = items[j];
      if (it.status === 'win') wins++;
      else if (it.status === 'loss') losses++;
      else if (it.status === 'breakeven') be++;
      profit += Number(it.profitLoss || 0);
      var fm = Number(it.floatingMax || 0);
      if (fm > floatMax) floatMax = fm;
    }
    var closed = wins + losses + be;
    var winRate = closed > 0 ? Math.round((wins / closed) * 100) : 0;
    recap.appendRow([
      keys[k],
      dayNames[group.date.getDay()],
      items.length,
      wins, losses, be,
      winRate + '%',
      profit,
      DAILY_TARGET,
      profit >= DAILY_TARGET ? 'YES' : 'NO',
      profit <= -MAX_DAILY_LOSS ? 'YES' : 'NO',
      floatMax
    ]);
  }
}

function _json(obj) {
  return ContentService
    .createTextOutput(JSON.stringify(obj))
    .setMimeType(ContentService.MimeType.JSON);
}
