--!strict
return {
    manifest = { id = "example.hello-rift", name = "Hello Rift", version = "1.0.0", apiVersion = "1", dependencies = {} },
    start = function(context) context.log("Hello from a Rift mod!") end,
    stop = function(context) context.log("Goodbye from a Rift mod!") end,
}
