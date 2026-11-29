--!strict

export type ModConfig = {
    get: (self: any, key: string?) -> any,
    set: (self: any, key: string, value: any) -> (boolean, string?),
    save: (self: any) -> (boolean, string?),
    reload: (self: any) -> (boolean, string?),
    isDirty: (self: any) -> boolean,
}

export type ModManifest = {
    id: string,
    name: string,
    version: string,
    apiVersion: string,
    dependencies: { [string]: string }?,
    config: { [string]: any }?,
}

export type ModContext = {
    id: string,
    name: string,
    version: string,
    apiVersion: string,
    log: (message: string) -> (),
    config: ModConfig,
    events: {
        on: (self: any, eventName: string, callback: (...any) -> ()) -> any,
        emit: (self: any, eventName: string, ...any) -> number,
    },
}

export type ModDefinition = {
    manifest: ModManifest,
    start: (context: ModContext) -> (),
    stop: ((context: ModContext) -> ())?,
}

return {}
