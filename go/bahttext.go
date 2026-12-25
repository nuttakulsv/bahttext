// Package bahttext writes an amount of money in Thai words.
package bahttext

import (
	"fmt"
	"math/big"
	"regexp"
	"strconv"
	"strings"
)

var (
	digits = [...]string{"", "หนึ่ง", "สอง", "สาม", "สี่", "ห้า", "หก", "เจ็ด", "แปด", "เก้า"}
	places = [...]string{"", "สิบ", "ร้อย", "พัน", "หมื่น", "แสน"}
	amount = regexp.MustCompile(`^([+-]?)(\d+|\d{1,3}(?:,\d{3})+)(?:\.(\d+))?$`)
)

// Text reads an amount such as "1,234.50". It rounds half up to the satang.
// It takes a string because a float64 cannot hold every amount of money exactly.
// Decimal types fit with their String method.
func Text(s string) (string, error) {
	m := amount.FindStringSubmatch(strings.TrimSpace(s))
	if m == nil || len(m[2]) > 80 {
		return "", fmt.Errorf("bahttext: not an amount: %q", s)
	}
	decimals := m[3] + "000"
	satang, _ := new(big.Int).SetString(strings.ReplaceAll(m[2], ",", "")+decimals[:2], 10)
	if decimals[2] >= '5' {
		satang.Add(satang, big.NewInt(1))
	}
	return write(satang.String(), m[1] == "-"), nil
}

// Satang reads an amount kept in satang, so 12150 is 121.50 baht.
func Satang(n int64) string {
	s, negative := strings.CutPrefix(strconv.FormatInt(n, 10), "-")
	return write(s, negative)
}

func write(satang string, negative bool) string {
	if satang == "0" {
		return "ศูนย์บาทถ้วน"
	}
	satang = strings.Repeat("0", max(0, 3-len(satang))) + satang
	cut := len(satang) - 2
	var b strings.Builder
	if negative {
		b.WriteString("ลบ")
	}
	if baht := satang[:cut]; baht != "0" {
		b.WriteString(read(baht) + "บาท")
	}
	if rest := read(strings.TrimLeft(satang[cut:], "0")); rest != "" {
		b.WriteString(rest + "สตางค์")
	} else {
		b.WriteString("ถ้วน")
	}
	return b.String()
}

// read takes a whole number without leading zeros. Zero reads as nothing.
func read(s string) string {
	text := ""
	if len(s) > 6 {
		text = read(s[:len(s)-6]) + "ล้าน"
		s = s[len(s)-6:]
	}
	for i := range len(s) {
		digit, place := s[i]-'0', len(s)-1-i
		switch {
		case digit == 0:
		case place == 0 && digit == 1 && text != "":
			text += "เอ็ด"
		case place == 1 && digit == 1:
			text += "สิบ"
		case place == 1 && digit == 2:
			text += "ยี่สิบ"
		default:
			text += digits[digit] + places[place]
		}
	}
	return text
}
