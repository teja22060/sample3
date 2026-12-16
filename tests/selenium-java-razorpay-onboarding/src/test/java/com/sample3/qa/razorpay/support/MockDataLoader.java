package com.sample3.qa.razorpay.support;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.fasterxml.jackson.databind.node.ObjectNode;
import com.sample3.qa.razorpay.TestContext;
import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;

public final class MockDataLoader {
  private static final ObjectMapper MAPPER = new ObjectMapper();

  private MockDataLoader() {}

  public static JsonNode loadRoot() throws IOException {
    Path root = TestContext.mockDataRoot();
    if (!Files.isDirectory(root)) {
      throw new IllegalStateException("Mock data root not found: " + root);
    }
    ObjectNode bundle = MAPPER.createObjectNode();
    bundle.put("root", root.toString());
    bundle.set("users", readJson(root.resolve("users.json")));
    bundle.set("documents", readJson(root.resolve("documents.json")));
    bundle.set("invalid_values", readJson(root.resolve("invalid_values.json")));
    bundle.set("explicit_waits", readJson(root.resolve("explicit_waits.json")));
    bundle.set("otp_and_ckyc", readJson(root.resolve("otp_and_ckyc.json")));
    bundle.set("bank_accounts", readJson(root.resolve("bank_accounts.json")));
    return bundle;
  }

  public static JsonNode entity(String entityKey) throws IOException {
    Path file = TestContext.mockDataRoot().resolve("entities").resolve(entityKey + ".json");
    return readJson(file);
  }

  public static JsonNode invalidField(String section, String field) {
    JsonNode root = TestContext.mockRoot();
    return root.path("invalid_values").path(section).path(field);
  }

  public static Path uploadFile(String placeholderKey) throws IOException {
    JsonNode docs = TestContext.mockRoot().path("documents");
    String filename = docs.path("placeholder_files").path(placeholderKey).asText();
    if (filename == null || filename.isEmpty()) {
      throw new IllegalArgumentException("Unknown placeholder_files key: " + placeholderKey);
    }
    Path file = TestContext.mockDataRoot().resolve("files").resolve(filename).normalize();
    if (!Files.exists(file)) {
      throw new IllegalStateException("Upload fixture missing: " + file);
    }
    return file;
  }

  private static JsonNode readJson(Path path) throws IOException {
    return MAPPER.readTree(Files.readString(path));
  }
}