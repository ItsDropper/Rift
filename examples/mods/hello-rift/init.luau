--!strict

return {
    manifest = {
        id = "example.hello-rift",
        name = "Hello Rift",
        version = "1.0.0",
        apiVersion = "1",
        dependencies = {},
        config = {
            enabled = true,
            greeting = "Hello from a Rift mod!",
        },
    },

    start = function(context)
        if context.config:get("enabled") then
            context.log(context.config:get("greeting"))
        end
    end,

    stop = function(context)
        context.log("Goodbye from a Rift mod!")
    end,
}
