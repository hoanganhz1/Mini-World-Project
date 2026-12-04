local playNode

function g_FuncRectSelectStart(x, y, duration)
  duration = duration or 0.3
  local scene = GetInst("MiniUISceneMgr"):getCurrentSceneRootNode()
  if not scene then
    return
  end
  if playNode then
    playNode:removeFromParent()
    playNode = nil
  end
  playNode = UIPackage:createObject("ugc_sceneeditor", "SelectEffect")
  scene:addChild(playNode)
  playNode:setPosition(x, y)
  local circle = playNode:getChild("n8")
  local img = playNode:getChild("img")
  img:setScale(0.1, 0.1)
  local targetScale = 1.2
  if GetClientInfo():isAndroid() then
    circle:setScale(1.5, 1.5)
    targetScale = 3.75
  end
  local t = GTween:to(cc.p(img:getScaleX(), img:getScaleY()), cc.p(targetScale, targetScale), duration):setTarget(img, Scale_TweenPropType)
  GetInst("MiniUIComponents"):run(t, "GTweener.onComplete", function()
    if playNode then
      playNode:removeFromParent()
      playNode = nil
    end
  end)
end

function g_FuncRemoveSelectEffectNode()
  if playNode then
    playNode:removeFromParent()
    playNode = nil
  end
end
