local digproFrameCtrl = Class("digproFrameCtrl", ClassList.UIBaseCtrl)

function digproFrameCtrl:Create(param)
  return ClassList.digproFrameCtrl.new(param)
end

function digproFrameCtrl:Init(param)
  self.super:Init(param)
end

function digproFrameCtrl:Start()
  self.super:Start()
  self.view:InitView()
end

function digproFrameCtrl:InitView()
  local isShow = false
  local Ctrl
  if CurMainPlayer:getPCControl() then
    Ctrl = CurMainPlayer:getPCControl()
  elseif CurMainPlayer:getTouchControl() then
    Ctrl = CurMainPlayer:getTouchControl()
  end
  if Ctrl and Ctrl:isShowDigProgress() then
    isShow = true
  end
  local playerControl = tolua.cast(CurMainPlayer, "PlayerControl")
  if isShow == true and playerControl and playerControl:getDigProgress() >= 0 then
    if GetClientInfo():isMobile() then
      self.view.widgets.mainFrameCtrl:setSelectedIndex(0)
    else
      self.view.widgets.mainFrameCtrl:setSelectedIndex(1)
    end
    local pro = playerControl:getDigProgress() or 0
    local isRight = playerControl:isRightToolDigging()
    self.view.widgets.pic_white:setFillAmount(pro)
    self.view.widgets.pic_white:setColor({
      r = 255,
      g = 255,
      b = 255
    })
    self.view.widgets.digproFrame:setVisible(true)
    if isRight == false then
      local toolId = playerControl:getRightToolId() or 0
      if toolId ~= 0 then
        self.view.widgets.pic_white:setColor({
          r = 244,
          g = 30,
          b = 49
        })
        local tex = MiniuiGetModelIconParams(toolId)
        if tex then
          self.view.widgets.loader_item:setTexture(tex)
        else
          tex = MiniuiGetItemIconTexture(toolId)
          if tex then
            self.view.widgets.loader_item:setTexture(tex)
          end
        end
        self.view.widgets.loader_item:setColor({
          r = 255,
          g = 255,
          b = 255
        })
      end
      self.view.widgets.tex_expo:setVisible(false)
    else
      self.view.widgets.loader_item:setTexture(nil)
      local showExpo = playerControl:isShowExploiting()
      if showExpo == true then
        self.view.widgets.tex_expo:setText(GetS(2100))
        self.view.widgets.tex_expo:setVisible(true)
      end
    end
  else
    self.view.widgets.loader_item:setTexture(nil)
  end
end

function digproFrameCtrl:Refresh()
  self.super:Refresh()
end

function digproFrameCtrl:Reset()
  self.super:Reset()
end

function digproFrameCtrl:FGUIHandleEvent(eventName)
end
