# bahttext แปลงตัวเลขเป็นตัวอักษรไทย บาทและสตางค์

[![ci](https://github.com/nuttakulsv/bahttext/actions/workflows/ci.yml/badge.svg)](https://github.com/nuttakulsv/bahttext/actions/workflows/ci.yml)
[English](README.en.md)

แปลงจำนวนเงินเป็นคำอ่านแบบสูตร BAHTTEXT ใน Excel ใช้ได้ใน TypeScript, JavaScript, Go, Java, Python, PostgreSQL และ MySQL ทุกภาษาให้คำตอบตรงกันถึงสตางค์ ไม่มี dependency

**[ลองบนเว็บได้เลย](https://nuttakulsv.github.io/bahttext/)** วางทั้งคอลัมน์จาก Excel ก็ได้

[![พิมพ์ 121121.21 ได้ หนึ่งแสนสองหมื่นหนึ่งพันหนึ่งร้อยยี่สิบเอ็ดบาทยี่สิบเอ็ดสตางค์](docs/web.webp)](https://nuttakulsv.github.io/bahttext/)

## ใช้งาน

### TypeScript และ JavaScript

```sh
npm install github:nuttakulsv/bahttext
```

```ts
import { bahttext } from '@nuttakulsv/bahttext';

bahttext(121.5);          // หนึ่งร้อยยี่สิบเอ็ดบาทห้าสิบสตางค์
bahttext('1,000,000.00'); // หนึ่งล้านบาทถ้วน
bahttext(10n ** 12n);     // หนึ่งล้านล้านบาทถ้วน
```

### Go

```sh
go get github.com/nuttakulsv/bahttext/go
```

```go
import bahttext "github.com/nuttakulsv/bahttext/go"

text, err := bahttext.Text("121.50") // หนึ่งร้อยยี่สิบเอ็ดบาทห้าสิบสตางค์
text = bahttext.Satang(12150)        // เก็บเงินเป็นสตางค์ก็ใช้ตัวนี้
```

### Python

```sh
pip install "git+https://github.com/nuttakulsv/bahttext#subdirectory=python"
```

```python
from bahttext import bahttext

bahttext("121.50")  # รับ Decimal, int, float ด้วย
```

### Java 17 ขึ้นไป

```xml
<repositories>
  <repository><id>jitpack.io</id><url>https://jitpack.io</url></repository>
</repositories>

<dependency>
  <groupId>com.github.nuttakulsv</groupId>
  <artifactId>bahttext</artifactId>
  <version>v1.0.1</version>
</dependency>
```

```java
import io.github.nuttakulsv.bahttext.BahtText;

BahtText.of(new BigDecimal("121.50"));
```

### PostgreSQL และ MySQL

รันไฟล์ [`sql/postgres.sql`](sql/postgres.sql) หรือ [`sql/mysql.sql`](sql/mysql.sql) หนึ่งครั้ง แล้วเรียกในรายงานได้เลย

```sql
select total, bahttext(total) from invoices;
```

## กฎการอ่าน

| จำนวน | คำอ่าน | |
|---|---|---|
| `0` | ศูนย์บาทถ้วน | |
| `0.25` | ยี่สิบห้าสตางค์ | ไม่ถึงหนึ่งบาทไม่ขึ้นต้นด้วย "ศูนย์บาท" |
| `101` | หนึ่งร้อยเอ็ดบาทถ้วน | หลักหน่วยเป็น 1 อ่านว่า "เอ็ด" เมื่อมีหลักอื่นนำหน้า |
| `21000001` | ยี่สิบเอ็ดล้านเอ็ดบาทถ้วน | |
| `1.005` | หนึ่งบาทหนึ่งสตางค์ | เศษตั้งแต่ครึ่งสตางค์ปัดขึ้น |
| `1000000000000` | หนึ่งล้านล้านบาทถ้วน | |
| `-1` | ลบหนึ่งบาทถ้วน | |

ข้อความที่กำกวม เช่น `1,23` หรือ `1e3` จะ error ไม่เดาให้ เพราะเดาผิดบนเช็คแพงกว่า ส่วน number ของ JavaScript ที่ใหญ่เกิน 90 ล้านล้าน เก็บสตางค์ได้ไม่ครบแล้ว จึง error ให้ส่งเป็น string แทน

## ทำไมเชื่อได้

[`vectors.tsv`](vectors.tsv) มีจำนวนเงิน 1,200 ค่าพร้อมคำตอบ ทุกภาษาต้องตอบตรงทุกค่าทุกครั้งที่ push รวมถึงใน PostgreSQL, MySQL และ MariaDB จริง

จะทำภาษาอื่นเพิ่มก็ใช้ไฟล์เดียวกันนี้ตรวจได้ ส่ง pull request มาได้เลย

## ที่เกี่ยวข้อง

- [thai-speakable](https://github.com/nuttakulsv/thai-speakable) แปลงทั้งประโยคให้ระบบอ่านออกเสียงอ่านถูก
- [thai-etax-invoice](https://github.com/nuttakulsv/thai-etax-invoice) สร้างและเซ็น XML ของ e-Tax Invoice
- [thai-tax-id](https://github.com/nuttakulsv/thai-tax-id) ค้นชื่อ ที่อยู่ และ VAT จากเลขผู้เสียภาษี
- [promptpay-slip-parser](https://github.com/nuttakulsv/promptpay-slip-parser) อ่านสลิปโอนเงินและกันสลิปซ้ำ

MIT
