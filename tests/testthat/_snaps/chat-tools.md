# can only set/register tools

    Code
      chat$register_tools(list(tool_def, 1))
    Condition
      Error in `chat$register_tools()`:
      ! `tools[[2]]` must be a <ToolDef>, not the number 1.
    Code
      chat$set_tools(list(tool_def, 1))
    Condition
      Error in `chat$set_tools()`:
      ! `tools[[2]]` must be a <ToolDef>, not the number 1.

# overwriting a tool yields a message

    Code
      chat$register_tool(my_tool)
    Message
      Replacing existing my_tool tool.

# invoke_tools() echoes tool requests and results

    Code
      . <- coro::collect(invoke_tools(turn, echo = "output"))
    Message
      ( ) [tool call] my_tool()
      o #> 1
      ( ) [tool call] my_tool(x = 1)
      # #> Error: Unused argument: x
      ( ) [tool call] tool_list()
      # #> Error: Tool returned a list, which ellmer cannot send to the model.
        #> i Tools must return a string, atomic vector, `Content` (or list of
      `Content`), `json`, or an `AsIs`-wrapped value.
        #> i Wrap with `I()` to send the R object's `format()` representation, or
      convert explicitly with `jsonlite::toJSON()`.
      ( ) [tool call] tool_chr()
      o #> a
        #> b
        #> c
      ( ) [tool call] tool_abort()
      # #> Error: Unexpected input
        #> i Please revise and try again.

# invoke_tools_async() echoes tool requests and results

    Code
      . <- sync(gen_async_promise_all(invoke_tools_async(turn, echo = "output")))
    Message
      ( ) [tool call] my_tool()
      ( ) [tool call] my_tool(x = 1)
      ( ) [tool call] tool_list()
      ( ) [tool call] tool_chr()
      ( ) [tool call] tool_abort()
      # #> Error: Unused argument: x
      # #> Error: Unexpected input
        #> i Please revise and try again.
      o #> 1
      # #> Error: Tool returned a list, which ellmer cannot send to the model.
        #> i Tools must return a string, atomic vector, `Content` (or list of
      `Content`), `json`, or an `AsIs`-wrapped value.
        #> i Wrap with `I()` to send the R object's `format()` representation, or
      convert explicitly with `jsonlite::toJSON()`.
      o #> a
        #> b
        #> c
    Code
      . <- sync(coro::async_collect(invoke_tools_async(turn, echo = "output")))
    Message
      ( ) [tool call] my_tool()
      o #> 1
      ( ) [tool call] my_tool(x = 1)
      # #> Error: Unused argument: x
      ( ) [tool call] tool_list()
      # #> Error: Tool returned a list, which ellmer cannot send to the model.
        #> i Tools must return a string, atomic vector, `Content` (or list of
      `Content`), `json`, or an `AsIs`-wrapped value.
        #> i Wrap with `I()` to send the R object's `format()` representation, or
      convert explicitly with `jsonlite::toJSON()`.
      ( ) [tool call] tool_chr()
      o #> a
        #> b
        #> c
      ( ) [tool call] tool_abort()
      # #> Error: Unexpected input
        #> i Please revise and try again.

# tool error warnings

    Code
      warn_tool_errors(errors)
    Condition
      Warning:
      Failed to evaluate 2 tool calls.
      x [returns_json (call1)]: The JSON was invalid: {[1, 2, 3]}
      x [throws (call2)]: went boom!

