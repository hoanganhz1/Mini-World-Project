_G.GameVMConfigEx = {
  dynamic = {
    service = "services.dynamic",
    methods = {
      testShowGameTips = {
        desc = "\229\188\185\229\135\186tips \229\143\130\230\149\176:str:string time:number => ErrorCode.OK",
        host = 1,
        isOpen = true
      },
      apiCall = {
        desc = "\233\128\154\231\148\168\229\143\145\232\181\183\229\138\168\230\128\129\230\140\135\228\187\164\232\176\131\231\148\168\230\142\165\229\143\163 \229\143\130\230\149\176\239\188\154token:string, objId:number, cmd:string, ...:\228\184\141\229\174\154\229\143\130 => ErrorCode.OK",
        host = 1,
        isOpen = true
      }
    }
  }
}
