package io.github.nuttakulsv.bahttext;

import java.math.BigDecimal;
import java.math.RoundingMode;

/** Writes an amount of money in Thai words. */
public final class BahtText {
    private static final String[] DIGITS = {"", "หนึ่ง", "สอง", "สาม", "สี่", "ห้า", "หก", "เจ็ด", "แปด", "เก้า"};
    private static final String[] PLACES = {"", "สิบ", "ร้อย", "พัน", "หมื่น", "แสน"};

    private BahtText() {}

    /** 121.50 is หนึ่งร้อยยี่สิบเอ็ดบาทห้าสิบสตางค์. Rounds half up to the satang. */
    public static String of(BigDecimal amount) {
        // new BigDecimal("1E+999999999") is short to write and gigabytes to print.
        long wholeDigits = (long) amount.precision() - amount.scale();
        if (wholeDigits > 60) throw new IllegalArgumentException("amount is too long");
        if (wholeDigits < -2) return "ศูนย์บาทถ้วน";
        String satang = amount.setScale(2, RoundingMode.HALF_UP).abs().unscaledValue().toString();
        if (satang.equals("0")) return "ศูนย์บาทถ้วน";
        satang = "0".repeat(Math.max(0, 3 - satang.length())) + satang;
        int cut = satang.length() - 2;
        String baht = satang.substring(0, cut);
        String rest = read(satang.substring(cut));
        return (amount.signum() < 0 ? "ลบ" : "")
            + (baht.equals("0") ? "" : read(baht) + "บาท")
            + (rest.isEmpty() ? "ถ้วน" : rest + "สตางค์");
    }

    public static String of(long baht) {
        return of(BigDecimal.valueOf(baht));
    }

    /** Zero reads as nothing. */
    private static String read(String number) {
        StringBuilder text = new StringBuilder();
        if (number.length() > 6) {
            text.append(read(number.substring(0, number.length() - 6))).append("ล้าน");
            number = number.substring(number.length() - 6);
        }
        for (int i = 0; i < number.length(); i++) {
            int digit = number.charAt(i) - '0';
            int place = number.length() - 1 - i;
            if (digit == 0) continue;
            if (place == 0 && digit == 1 && text.length() > 0) text.append("เอ็ด");
            else if (place == 1 && digit == 1) text.append("สิบ");
            else if (place == 1 && digit == 2) text.append("ยี่สิบ");
            else text.append(DIGITS[digit]).append(PLACES[place]);
        }
        return text.toString();
    }
}
