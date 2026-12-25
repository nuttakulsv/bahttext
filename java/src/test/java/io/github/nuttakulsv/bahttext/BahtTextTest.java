package io.github.nuttakulsv.bahttext;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertThrows;
import static org.junit.jupiter.api.Assertions.assertTrue;

import java.math.BigDecimal;
import java.nio.file.Files;
import java.nio.file.Path;
import org.junit.jupiter.api.Test;

class BahtTextTest {
    @Test
    void vectors() throws Exception {
        var lines = Files.readAllLines(Path.of("../vectors.tsv"));
        assertTrue(lines.size() > 1000);
        for (String line : lines) {
            String[] pair = line.split("\t");
            assertEquals(pair[1], BahtText.of(new BigDecimal(pair[0].replace(",", ""))), pair[0]);
        }
    }

    @Test
    void whole() {
        assertEquals("หนึ่งล้านบาทถ้วน", BahtText.of(1_000_000));
        assertEquals("หนึ่งล้านบาทถ้วน", BahtText.of(new BigDecimal("1E+6")));
    }

    @Test
    void hugeExponents() {
        assertThrows(IllegalArgumentException.class, () -> BahtText.of(new BigDecimal("1E+999999999")));
        assertEquals("ศูนย์บาทถ้วน", BahtText.of(new BigDecimal("1E-999999999")));
        assertEquals("หนึ่งสตางค์", BahtText.of(new BigDecimal("0.005")));
    }
}
