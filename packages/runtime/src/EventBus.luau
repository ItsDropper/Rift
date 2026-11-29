--!strict
local EventBus = {}
EventBus.__index = EventBus
function EventBus.new(logger: (string, string) -> ())
    return setmetatable({ listeners = {}, logger = logger }, EventBus)
end
function EventBus.subscribe(self, owner: string, eventName: string, callback: (...any) -> ()): any
    assert(type(eventName) == "string" and eventName ~= "", "event name must be non-empty")
    assert(type(callback) == "function", "event callback must be a function")
    local listener = { owner = owner, callback = callback, connected = true }
    local bucket = self.listeners[eventName]
    if bucket == nil then bucket = {}; self.listeners[eventName] = bucket end
    table.insert(bucket, listener)
    local connection = {}
    connection.Disconnect = function(_connection)
        listener.connected = false
    end
    connection.disconnect = connection.Disconnect
    return connection
end
function EventBus.emit(self, eventName: string, ...: any): number
    local bucket = self.listeners[eventName]
    if bucket == nil then return 0 end
    local snapshot = table.clone(bucket)
    local delivered = 0
    for _, listener in snapshot do
        if listener.connected then
            local ok, failure = pcall(listener.callback, ...)
            if ok then
                delivered += 1
            else
                listener.connected = false
                self.logger("ERROR", string.format("Listener from %s failed on event %s: %s", listener.owner, eventName, tostring(failure)))
            end
        end
    end
    local remaining = {}
    for _, listener in bucket do
        if listener.connected then table.insert(remaining, listener) end
    end
    self.listeners[eventName] = if #remaining > 0 then remaining else nil
    return delivered
end
function EventBus.disconnectOwner(self, owner: string)
    for eventName, bucket in self.listeners do
        local remaining = {}
        for _, listener in bucket do
            if listener.owner ~= owner and listener.connected then table.insert(remaining, listener) end
        end
        self.listeners[eventName] = if #remaining > 0 then remaining else nil
    end
end
return EventBus
