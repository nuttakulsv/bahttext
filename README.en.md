# bahttext

[ภาษาไทย](README.md) · [Try it in the browser](https://nuttakulsv.github.io/bahttext/)

Writes an amount of money in Thai words, like BAHTTEXT in Excel. TypeScript, JavaScript, Go, Java, Python, PostgreSQL and MySQL give the same answer to the satang. No dependencies.

```ts
bahttext(121.5) // หนึ่งร้อยยี่สิบเอ็ดบาทห้าสิบสตางค์
```

| | Install | Call |
|---|---|---|
| TypeScript | `npm install github:nuttakulsv/bahttext` | `bahttext('121.50')` |
| Go | `go get github.com/nuttakulsv/bahttext/go` | `bahttext.Text("121.50")`, `bahttext.Satang(12150)` |
| Python | `pip install "git+https://github.com/nuttakulsv/bahttext#subdirectory=python"` | `bahttext("121.50")` |
| Java 17+ | JitPack `com.github.nuttakulsv:bahttext:v1.0.1` | `BahtText.of(new BigDecimal("121.50"))` |
| PostgreSQL, MySQL | run [`sql/postgres.sql`](sql/postgres.sql) or [`sql/mysql.sql`](sql/mysql.sql) | `select bahttext(121.50)` |

- Rounds half up to the satang.
- A final 1 reads เอ็ด whenever another digit comes before it, so 101 is หนึ่งร้อยเอ็ด.
- Unclear text such as `1,23` or `1e3` is an error, never a guess. So is a JavaScript number too large to hold its satang: pass a string.
- Every push checks 1,200 amounts from [`vectors.tsv`](vectors.tsv) in every language and in real databases. Use the same file to add another language.

MIT
