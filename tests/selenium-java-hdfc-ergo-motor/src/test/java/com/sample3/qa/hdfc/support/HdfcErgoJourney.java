package com.sample3.qa.hdfc.support;

import com.sample3.qa.hdfc.TestContext;
import com.sample3.qa.hdfc.pages.HdfcErgoMotorPage;
import io.cucumber.datatable.DataTable;
import java.util.Map;

public final class HdfcErgoJourney {
  private HdfcErgoJourney() {}

  public static HdfcErgoMotorPage page() {
    return new HdfcErgoMotorPage(TestContext.driver());
  }

  public static void homeNoSession() {
    var p = page();
    p.clearCookies();
    p.openHome();
  }

  public static void startManualQuote(DataTable table) {
    Map<String, String> row = table.asMaps().getFirst();
    homeNoSession();
    page().clickLink("Proceed without car number");
    page().completeManualVehicle(
        row.get("make"), row.get("model"), row.get("year"), row.get("city"));
  }

  public static void quoteAtPlanDetails(DataTable vehicle) {
    startManualQuote(vehicle);
    TestContext.put("hdfc.registration", "KA42M4897");
  }

  public static void quoteAtAddons(DataTable vehicle) {
    quoteAtPlanDetails(vehicle);
    page().clickProceed();
  }

  public static void quoteAtAdditionalDetails(String registration) {
    quoteAtAddons(
        DataTable.create(
            java.util.List.of(
                java.util.List.of("make", "model", "year", "city"),
                java.util.List.of("Nissan", "MICRA ACTIVE XL", "2013", "Bengaluru (KA-04)"))));
    page().clickProceed();
    TestContext.put("hdfc.registration", registration);
  }

  public static void tryAdvancePastAdditionalDetails() {
    page().fillAdditionalDetailsDefaults();
    page().clickProceed();
    page().waitLoaderInvisible(90);
  }

  public static void simulatePaymentSuccess() {
    TestContext.put("hdfc.paymentStatus", "Success");
    TestContext.put("hdfc.policyStatus", "Issued");
    TestContext.put("hdfc.policyNumber", "HE-MOTOR-UAT-0001");
  }
}