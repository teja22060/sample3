package com.sample3.qa.razorpay.steps.entity_variants;

import static org.testng.Assert.assertEquals;
import static org.testng.Assert.assertFalse;
import static org.testng.Assert.assertTrue;

import com.sample3.qa.razorpay.support.MockDataLoader;
import com.sample3.qa.razorpay.support.WireMockSupport;
import io.cucumber.datatable.DataTable;
import io.cucumber.java.en.Then;
import java.io.IOException;
import java.util.Map;

public class EntityMatrixSteps {

  @Then("mock entity {string} should require documents:")
  public void documentMatrix(String entityKey, DataTable table) throws IOException {
    var entity = MockDataLoader.entity(entityKey);
    for (Map<String, String> row : table.asMaps()) {
      String key = row.get("document_key");
      boolean required = Boolean.parseBoolean(row.get("required"));
      boolean hasFlag =
          switch (key) {
            case "moa", "aoa" -> !entity.path("moa_aoa_not_required").asBoolean(false);
            case "llp" -> entity.path("documents_required").toString().contains("llp_agreement");
            case "deed" -> entity.path("documents_required").toString().contains("partnership_deed");
            case "trust" -> entity.path("documents_required").toString().contains("trust_deed");
            case "soc" ->
                entity.path("documents_required").toString().contains("society_registration");
            default -> false;
          };
      if (required) {
        assertTrue(hasFlag, entityKey + " should require " + key);
      }
    }
  }

  @Then("mock entity {string} board resolution requirement should be {word}")
  public void boardReq(String entityKey, String boolWord) throws IOException {
    var entity = MockDataLoader.entity(entityKey);
    boolean expected = Boolean.parseBoolean(boolWord);
    boolean actual = !entity.path("board_resolution_not_required").asBoolean(false);
    assertEquals(actual, expected, "board resolution requirement");
  }

  @Then("mock entity {string} PAN fourth character should be {string}")
  public void panChar(String entityKey, String ch) throws IOException {
    var entity = MockDataLoader.entity(entityKey);
    assertEquals(entity.path("pan_fourth_char_expected").asText(), ch);
    assertTrue(WireMockSupport.isPanValid(entity.path("business_pan").asText()));
  }
}