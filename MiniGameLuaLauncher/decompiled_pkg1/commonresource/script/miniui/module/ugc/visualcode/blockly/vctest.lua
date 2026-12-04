function VCTestStart()
  print("VCTestStart:")
  
  GetInst("VCWorkSpaceMgr"):TestLoadTopBlock()
  local FlyoutWorkspace = GetInst("VCWorkSpaceMgr"):GetFlyoutWorkspace()
  local topBlockDB = FlyoutWorkspace:GetTopBlockDB()
  local blockDB = FlyoutWorkspace:GetBlockDB()
  local workspaceCfg = FlyoutWorkspace:ToTable()
  local code = FlyoutWorkspace:ToCode()
  GetInst("UgcFileSystem"):SaveFile("data/GenerateCodeFlyout.lua", code)
  local MainWorkspace = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
  local maincode = MainWorkspace:ToCode()
  local mainjson = MainWorkspace:ToJson()
  GetInst("UgcFileSystem"):SaveFile("data/GenerateCodeMain.lua", maincode)
  GetInst("UgcFileSystem"):SaveFile("data/MainWorkspace.json", mainjson)
  local weakMain = {}
  setmetatable(weakMain, {__mode = "kv"})
  weakMain.topblockdb = MainWorkspace:GetTopBlockDB()
  weakMain.block1 = MainWorkspace.blockDB[1]
  MainWorkspace:ReleaseBlockDB()
  collectgarbage()
  local tableA = {name = "a"}
  local tableB = {name = "b"}
  weakMain.a = tableA
  weakMain.b = tableB
  tableA.p = tableB
  tableB.p = tableA
  tableA = nil
  collectgarbage()
  tableB = nil
  collectgarbage()
  local testmsg = "\229\166\130\230\158\156 %1 \229\136\153 %2 \229\144\166\229\136\153 %3 \231\187\147\230\157\159"
  local token = VCParseMsgToken(testmsg)
  local uuid = VCGenUUIDString()
  for i = 1, 10 do
    print(VCGenUUIDString())
  end
  print("VCTestStart:end")
end

g_TestGenCode = [[
    function EventMain_68429822(param)
        World:setHours(7);
    end
    ScriptSupportEvent:registerEvent("Player.ClickBlock",EventMain_68429822);
]]

function VCTestOnGenCodeBtnClick(sstype)
  local MainWorkspace = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
  GetInst("VCActorMgr"):Save()
  GetInst("VCWorkSpaceMgr"):SaveMainWorkspace()
  local code = GetInst("VCWorkSpaceMgr"):MainWorkspaceGenCode(sstype)
  g_TestGenCode = code
end

function VCOnChangeToRunMode()
  DoLuaScript(g_TestGenCode)
end
