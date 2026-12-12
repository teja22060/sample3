package com.sample3.qa.hdfc.support;

import com.sample3.qa.hdfc.TestContext;
import java.util.HashMap;
import java.util.Map;

/** Premium / GST / IDV calculation oracles for @calc scenarios. */
public final class HdfcErgoPremiumEngine {
  private static final String PREFIX = "calc.";

  private HdfcErgoPremiumEngine() {}

  public static void setGstRatePercent(int percent) {
    TestContext.put(PREFIX + "gstRate", String.valueOf(percent));
  }

  public static void useStandardIdvSchedule() {
    TestContext.put(PREFIX + "idvSchedule", "standard");
  }

  public static void setRoundingNearestRupee() {
    TestContext.put(PREFIX + "rounding", "nearest");
  }

  public static void loadComponents(Map<String, Long> components) {
    for (var e : components.entrySet()) {
      TestContext.put(PREFIX + "component." + normalizeKey(e.getKey()), String.valueOf(e.getValue()));
    }
  }

  public static void setBasicOd(long amount) {
    TestContext.put(PREFIX + "basicOd", String.valueOf(amount));
  }

  public static void setNcbPercent(int percent) {
    TestContext.put(PREFIX + "ncbPct", String.valueOf(percent));
  }

  public static void setThirdParty(long amount) {
    TestContext.put(PREFIX + "tp", String.valueOf(amount));
  }

  public static void calculateStandardBreakup() {
    long basicOd = longVal(PREFIX + "basicOd");
    int ncbPct = intVal(PREFIX + "ncbPct", 0);
    long tp = longVal(PREFIX + "tp");
    int gstRate = intVal(PREFIX + "gstRate", 18);

    long ncbAmt = Math.round(basicOd * ncbPct / 100.0);
    long netOd = basicOd - ncbAmt;
    long netTaxable = netOd + tp;
    long gst = Math.round(netTaxable * gstRate / 100.0);
    long total = netTaxable + gst;

    TestContext.put(PREFIX + "ncbAmt", String.valueOf(ncbAmt));
    TestContext.put(PREFIX + "netOd", String.valueOf(netOd));
    TestContext.put(PREFIX + "netTaxable", String.valueOf(netTaxable));
    TestContext.put(PREFIX + "gst", String.valueOf(gst));
    TestContext.put(PREFIX + "total", String.valueOf(total));
  }

  public static long expected(String key) {
    return longVal(PREFIX + key);
  }

  public static int idvPercentForAge(int ageYears) {
    if (ageYears <= 0) {
      return 95;
    }
    return switch (ageYears) {
      case 1 -> 85;
      case 2 -> 80;
      case 3 -> 70;
      case 4 -> 60;
      case 5 -> 50;
      default -> ageYears > 5 ? 50 : 95;
    };
  }

  public static long computeIdv(long exShowroom, int ageYears) {
    int pct = idvPercentForAge(ageYears);
    return Math.round(exShowroom * pct / 100.0);
  }

  private static String normalizeKey(String key) {
    return key.toLowerCase().replaceAll("[^a-z0-9]+", "_");
  }

  private static long longVal(String key) {
    String v = TestContext.get(key);
    if (v == null || v.isBlank()) {
      Map<String, String> alt = alternateComponent(key);
      if (alt.isEmpty()) {
        return 0L;
      }
      for (var e : alt.entrySet()) {
        TestContext.put(e.getKey(), e.getValue());
      }
      v = TestContext.get(key);
    }
    return v == null ? 0L : Long.parseLong(v.replaceAll("[^0-9]", ""));
  }

  private static Map<String, String> alternateComponent(String key) {
    Map<String, String> out = new HashMap<>();
    if (key.endsWith("basicOd")) {
      String v = TestContext.get(PREFIX + "component.basic_od_premium");
      if (v != null) {
        out.put(PREFIX + "basicOd", v);
      }
      v = TestContext.get(PREFIX + "component.basic_od");
      if (v != null) {
        out.put(PREFIX + "basicOd", v);
      }
    }
    if (key.endsWith("ncbPct")) {
      String v = TestContext.get(PREFIX + "component.ncb_discount_percent");
      if (v != null) {
        out.put(PREFIX + "ncbPct", v.replaceAll("[^0-9]", ""));
      }
    }
    if (key.endsWith("tp")) {
      String v = TestContext.get(PREFIX + "component.basic_third_party");
      if (v != null) {
        out.put(PREFIX + "tp", v);
      }
    }
    return out;
  }

  private static int intVal(String key, int defaultValue) {
    String v = TestContext.get(key);
    if (v == null || v.isBlank()) {
      return defaultValue;
    }
    return Integer.parseInt(v.replaceAll("[^0-9-]", ""));
  }
}