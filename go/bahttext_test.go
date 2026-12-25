package bahttext

import (
	"math"
	"os"
	"strings"
	"testing"
)

func TestVectors(t *testing.T) {
	file, err := os.ReadFile("../vectors.tsv")
	if err != nil {
		t.Fatal(err)
	}
	lines := strings.Split(strings.TrimSpace(string(file)), "\n")
	if len(lines) < 1000 {
		t.Fatal("vectors are missing")
	}
	for _, line := range lines {
		in, want, _ := strings.Cut(line, "\t")
		if got, err := Text(in); err != nil || got != want {
			t.Errorf("%s: got %s %v, want %s", in, got, err, want)
		}
	}
}

func TestSatang(t *testing.T) {
	for n, s := range map[int64]string{0: "0", 5: "0.05", -25: "-0.25", 12150: "121.50", 100: "1", math.MinInt64: "-92233720368547758.08"} {
		if want, _ := Text(s); Satang(n) != want {
			t.Errorf("%d: got %s, want %s", n, Satang(n), want)
		}
	}
}

func TestRejects(t *testing.T) {
	for _, bad := range []string{"", " ", "abc", "1e3", "1,23", "1.", ".5", "--1", "1 000", "NaN", "๑๒", strings.Repeat("9", 81)} {
		if got, err := Text(bad); err == nil {
			t.Errorf("%q was read as %s", bad, got)
		}
	}
}
