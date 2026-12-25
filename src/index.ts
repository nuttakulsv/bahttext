const DIGITS = ['', 'หนึ่ง', 'สอง', 'สาม', 'สี่', 'ห้า', 'หก', 'เจ็ด', 'แปด', 'เก้า'];
const PLACES = ['', 'สิบ', 'ร้อย', 'พัน', 'หมื่น', 'แสน'];
const AMOUNT = /^([+-]?)(\d+|\d{1,3}(?:,\d{3})+)(?:\.(\d+))?$/;

/** Reads a whole number without leading zeros. Zero reads as nothing. */
function read(digits: string): string {
  const head = digits.slice(0, -6);
  let text = head ? read(head) + 'ล้าน' : '';
  const block = digits.slice(-6);
  for (let i = 0; i < block.length; i++) {
    const digit = Number(block[i]);
    const place = block.length - 1 - i;
    if (digit === 0) continue;
    if (place === 0 && digit === 1 && text) text += 'เอ็ด';
    else if (place === 1 && digit === 1) text += 'สิบ';
    else if (place === 1 && digit === 2) text += 'ยี่สิบ';
    else text += DIGITS[digit]! + PLACES[place]!;
  }
  return text;
}

/**
 * Writes an amount of money in Thai words: 121.5 is หนึ่งร้อยยี่สิบเอ็ดบาทห้าสิบสตางค์.
 * Rounds half up to the satang. Pass a string or bigint for amounts a number cannot hold exactly.
 */
export function bahttext(amount: number | string | bigint): string {
  if (typeof amount === 'number') {
    if (!Number.isFinite(amount)) throw new RangeError(`not an amount: ${amount}`);
    // Above this a number has lost its satang, and the words would be wrong without anyone noticing.
    if (Math.abs(amount) > Number.MAX_SAFE_INTEGER / 100) throw new RangeError('too large for a number, pass a string or bigint');
    if (Math.abs(amount) < 1e-6) amount = 0; // String() would give 1e-7
  }
  const match = AMOUNT.exec(String(amount).trim());
  if (!match) throw new RangeError(`not an amount: ${amount}`);
  const [, sign, whole = '', fraction = ''] = match;
  if (whole.length > 80) throw new RangeError('amount is too long');
  const decimals = fraction.padEnd(3, '0');
  const satang = BigInt(whole.replaceAll(',', '') + decimals.slice(0, 2)) + (decimals[2]! >= '5' ? 1n : 0n);
  if (satang === 0n) return 'ศูนย์บาทถ้วน';

  const baht = satang / 100n;
  const rest = satang % 100n;
  return (sign === '-' ? 'ลบ' : '')
    + (baht ? read(String(baht)) + 'บาท' : '')
    + (rest ? read(String(rest)) + 'สตางค์' : 'ถ้วน');
}

export default bahttext;
