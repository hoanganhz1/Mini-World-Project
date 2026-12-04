local scriptContext = game:GetService("ScriptContext")
local CoreUi = game:GetService("CoreUi")
local touchEnabled = game:GetService("UserInputService").TouchEnabled
if touchEnabled then
  scriptContext:AddCoreScriptLocal("ContextActionTouch", "CoreScripts/ContextActionTouch", CoreUi)
end
scriptContext:AddCoreScriptLocal("TouchGui", "CoreScripts/TouchGui", CoreUi)
scriptContext:AddCoreScriptLocal("DefaultUi", "CoreScripts/DefaultUi", CoreUi)
if CoreUi:IsShowContentAssetTip() then
  scriptContext:AddCoreScriptLocal("ContentServiceAsset", "CoreScripts/ContentServiceAsset", CoreUi)
end

function wes_gamerun_client()
  return 0
end
