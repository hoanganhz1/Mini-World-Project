local MiniUIUpgradeView = Class("MiniUIUpgradeView")

function MiniUIUpgradeView:onLoad()
  print("onLoadonLoadonLoadonLoad", self.rootNode)
  if not self.rootNode then
    return
  end
  self.closeBtn = self.rootNode:getChildByPath("frame.n5")
  self.gruop = self.rootNode:getChild("n43")
  self.btn_bind_pwd = self.rootNode:getChild("btn_1")
  self.btn_bind_mobile = self.rootNode:getChild("btn_2")
  self.btn_bind_wechat = self.rootNode:getChild("btn_3")
  self.btn_bind_qq = self.rootNode:getChild("btn_4")
end

function MiniUIUpgradeView:init()
end

function MiniUIUpgradeView:updateUI(bindcount, bindstate, define)
  local UIName = define.UIName
  local pos = {
    [1] = {70},
    [2] = {100, 200},
    [3] = {
      70,
      150,
      230
    },
    [4] = {
      70,
      130,
      190,
      250
    }
  }
  local k = 0
  for i = 1, #UIName do
    if bindstate[i] then
      k = k + 1
      self:showOrHideUI(UIName[i], true)
    else
      self:showOrHideUI(UIName[i], false)
    end
  end
  self.gruop:setLineGap(120 / bindcount)
end

function MiniUIUpgradeView:showOrHideUI(name, isShow)
  self["btn_bind_" .. name]:setVisible(isShow)
end
