-- SELECT bahttext(121.50);  -- หนึ่งร้อยยี่สิบเอ็ดบาทห้าสิบสตางค์
DROP FUNCTION IF EXISTS bahttext;
DELIMITER $$
CREATE FUNCTION bahttext(amount DECIMAL(65, 10)) RETURNS TEXT CHARACTER SET utf8mb4
DETERMINISTIC NO SQL
BEGIN
  DECLARE rounded DECIMAL(58, 2) DEFAULT ROUND(ABS(amount), 2);
  DECLARE part VARCHAR(60) CHARACTER SET utf8mb4;
  DECLARE words TEXT CHARACTER SET utf8mb4;
  DECLARE answer TEXT CHARACTER SET utf8mb4 DEFAULT '';
  DECLARE part_no, i, digit, place INT DEFAULT 1;

  IF amount IS NULL THEN RETURN NULL; END IF;
  IF rounded = 0 THEN RETURN 'ศูนย์บาทถ้วน'; END IF;

  WHILE part_no <= 2 DO
    SET part = TRIM(LEADING '0' FROM SUBSTRING_INDEX(CAST(rounded AS CHAR), '.', IF(part_no = 1, 1, -1)));
    SET words = '', i = 1;
    WHILE i <= CHAR_LENGTH(part) DO
      SET digit = CAST(SUBSTRING(part, i, 1) AS UNSIGNED), place = MOD(CHAR_LENGTH(part) - i, 6);
      SET words = CONCAT(words, CASE
        WHEN digit = 0 THEN ''
        WHEN place = 0 AND digit = 1 AND words <> '' THEN 'เอ็ด'
        WHEN place = 1 AND digit = 1 THEN 'สิบ'
        WHEN place = 1 AND digit = 2 THEN 'ยี่สิบ'
        ELSE CONCAT(ELT(digit, 'หนึ่ง', 'สอง', 'สาม', 'สี่', 'ห้า', 'หก', 'เจ็ด', 'แปด', 'เก้า'),
                    ELT(place + 1, '', 'สิบ', 'ร้อย', 'พัน', 'หมื่น', 'แสน'))
      END);
      IF place = 0 AND i < CHAR_LENGTH(part) THEN SET words = CONCAT(words, 'ล้าน'); END IF;
      SET i = i + 1;
    END WHILE;
    IF part_no = 1 AND words <> '' THEN SET answer = CONCAT(words, 'บาท'); END IF;
    IF part_no = 2 THEN SET answer = CONCAT(answer, IF(words = '', 'ถ้วน', CONCAT(words, 'สตางค์'))); END IF;
    SET part_no = part_no + 1;
  END WHILE;
  RETURN CONCAT(IF(amount < 0, 'ลบ', ''), answer);
END$$
DELIMITER ;
