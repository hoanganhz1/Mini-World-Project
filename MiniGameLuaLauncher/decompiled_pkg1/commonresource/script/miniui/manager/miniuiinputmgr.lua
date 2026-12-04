local MiniUiInputMgr = Class("MiniUiInputMgr")
local instance

function MiniUiInputMgr:GetInst()
  if instance == nil then
    instance = ClassList.MiniUiInputMgr.instance()
  end
  return instance
end

function MiniUiInputMgr:Init()
  self.objtable = {}
  self.touchtable = {}
  self.spaces = {}
  self.defaultSpace = 5
end

function MiniUiInputMgr:RegNode(obj, node, space)
  if self.objtable[obj] then
    return
  end
  if space ~= nil then
    self.spaces[obj] = space
  else
    self.spaces[obj] = self.defaultSpace
  end
  if GetClientInfo():isMobile() then
    GetInst("MiniUIEventDispatcher"):addEventListener(obj, UIEventType_MobileSoftKeyboardHeightChange, function(lobj, context)
      if lobj then
        local softheight = lobj:getSoftKeyboardHeight()
        local oldy = node:getY()
        local heigt = node:getHeight()
        local temp = node:localToGlobal({x = 0, y = 0})
        local nodeParent = node:findParent()
        local calalbutton = 0
        local scence = GetInst("MiniUISceneMgr"):getCurrentSceneRootNode()
        if nodeParent then
          local h = oldy + heigt
          local pos = nodeParent:localToGlobal({x = 0, y = h})
          calalbutton = scence:getHeight() - pos.y
        else
          local pos = node:localToGlobal({x = 0, y = y})
          calalbutton = scence:getHeight() - pos.y
        end
        local lspace = self.spaces[lobj]
        if lspace ~= nil then
        else
          lspace = self.defaultSpace
        end
        local newy = oldy - softheight - lspace + calalbutton
        node:setY(newy)
        if not self.objtable[lobj] then
          self.objtable[lobj] = {}
          self.objtable[lobj].oldy = oldy
          self.objtable[lobj].node = node
        end
      end
    end)
    GetInst("MiniUIEventDispatcher"):addEventListener(obj, UIEventType_CloseShowSoftKeyboard, function(lobj, context)
      self:Recovery(lobj)
    end)
  end
end

function MiniUiInputMgr:Recovery(obj)
  self:RemoveTimer(obj)
  if self.objtable[obj] then
    local oldy = self.objtable[obj].oldy
    if not tolua.isnull(self.objtable[obj].node) then
      self.objtable[obj].node:setY(oldy)
    end
    self.objtable[obj] = nil
  end
end

function MiniUiInputMgr:RemoveNode(obj)
  self.spaces[obj] = nil
  self:Recovery(obj)
end

function MiniUiInputMgr:RemoveTimer(obj)
  if self.touchtable[obj] then
    GetInst("MiniUIScheduler"):unreg(self.touchtable[obj])
    self.touchtable[obj] = nil
  end
end
