--!strict
export type ModManifest = {
    id: string,
    name: string,
    version: string,
    apiVersion: string,
    dependencies: { [string]: string }?,
}
export type ModContext = {
    id: string,
    name: string,
    version: string,
    apiVersion: string,
    log: (message: string) -> (),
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
