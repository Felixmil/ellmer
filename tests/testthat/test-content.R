test_that("invalid inputs give useful errors", {
  chat <- chat_openai_test()

  expect_snapshot(error = TRUE, {
    chat$chat(question = "Are unicorns real?")
    chat$chat(TRUE)
  })
})

test_that("can create content from a vector", {
  expect_equal(
    as_content(c("a", "b")),
    ContentText("a\n\nb")
  )
})

test_that("turn contents can be converted to text, markdown and HTML", {
  turn <- UserTurn(
    contents = list(
      ContentText("User input."),
      ContentImageInline("image/png", "abcd123"),
      ContentImageRemote("https://example.com/image.jpg", detail = ""),
      ContentJson(list(a = 1:2, b = "apple"))
    )
  )

  expect_snapshot(cat(contents_text(turn)))
  expect_snapshot(cat(contents_markdown(turn)))

  turns <- list(
    turn,
    AssistantTurn(list(ContentText("Here's your answer.")))
  )
  chat <- Chat$new(test_provider())
  chat$set_turns(turns)
  expect_snapshot(cat(contents_markdown(chat)))

  skip_if_not_installed("commonmark")
  expect_snapshot(cat(contents_html(turn)))
})


# Content types ----------------------------------------------------------------

test_that("thinking has useful representations", {
  ct <- ContentThinking("A **thought**.")
  expect_equal(contents_text(ct), NULL)
  expect_equal(format(ct), "<thinking>\nA **thought**.\n</thinking>\n")
  expect_equal(
    contents_markdown(ct),
    "<thinking>\nA **thought**.\n</thinking>\n"
  )
  expect_snapshot(cat(contents_html(ct)))
})

test_that("ContentToolRequest shows converted arguments", {
  my_tool <- tool(
    function(x, y, z) {},
    name = "my_tool",
    description = "A tool",
    arguments = list(
      x = type_array(type_number()),
      y = type_array(type_string()),
      z = type_enum(c("a", "b", "c"))
    )
  )
  content <- ContentToolRequest(
    "id",
    name = "my_tool",
    arguments = list(x = c(1, 2), y = c("a", "b"), z = "a"),
    tool = my_tool
  )
  expect_snapshot(cat(format(content)))

  # and very long arguments are truncated
  content <- ContentToolRequest(
    "id",
    name = "my_tool",
    arguments = list(x = rep(123, 1000), y = c("a", "b"), z = "a"),
    tool = my_tool
  )
  expect_snapshot(cat(format(content)))
})

test_that("ContentToolResult@error requires a string or an error condition", {
  expect_snapshot(error = TRUE, {
    ContentToolResult("id", error = TRUE)
    ContentToolResult("id", error = c("one", "two"))
  })
})

test_that("tool_result_string passes supported types through", {
  expect_identical(tool_result_string("hi"), "hi")
  expect_identical(tool_result_string(c("a", "b")), "a\nb")
  expect_identical(tool_result_string(c(1L, 2L)), "1\n2")
  expect_identical(tool_result_string(I(list(a = 1))), I(list(a = 1)))
  expect_s3_class(tool_result_string(ContentText("hi")), "ellmer::ContentText")
  values <- list(ContentText("a"), ContentText("b"))
  expect_identical(tool_result_string(values), values)
})

test_that("tool_result_string aborts for unsupported return types (#858)", {
  expect_snapshot(error = TRUE, tool_result_string(list(x = 1, y = 2)))

  Greeting <- S7::new_class(
    "Greeting",
    properties = list(msg = S7::class_character)
  )
  expect_snapshot(error = TRUE, tool_result_string(Greeting(msg = "hi")))
})

test_that("tool_string flattens list-of-Content to text", {
  req <- ContentToolRequest(id = "x", name = "t", arguments = list())
  res <- new_tool_result(
    req,
    result = list(ContentText("Hello"), ContentText("World"))
  )
  expect_equal(tool_string(res), "Hello\nWorld")
})
