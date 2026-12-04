local BlockSetHonorFrameCtrl = Class("BlockSetHonorFrameCtrl", ClassList.UIBaseCtrl)

function BlockSetHonorFrameCtrl:Create(param)
  return ClassList.BlockSetHonorFrameCtrl.new(param)
end

function BlockSetHonorFrameCtrl:Init(param)
end

function BlockSetHonorFrameCtrl:Start()
  print("\231\172\172\228\184\128\230\172\161\230\137\147\229\188\128\231\149\140\233\157\162\233\156\128\232\166\129\229\164\132\231\144\134\231\154\132\229\183\165\228\189\156")
end

function BlockSetHonorFrameCtrl:Refresh()
  if CurWorld ~= nil then
    local containerMgr = CurWorld:getContainerMgr()
    if containerMgr then
      local pos = self.model:GetIncomingParam()
      local container = containerMgr:getContainer(pos.posX, pos.posY, pos.posZ)
      if container then
        tolua.cast(container, "HonorFrameContainer")
        local id = container:getHonorId()
        local level = container:getLevel()
        self.model:SetByKey("NowSelectHonorID", id)
        self.model:SetByKey("NowSelectHonorLevel", level)
        self.model:SetCurSelectAchieve(id, level)
      end
    end
  end
  if not t_exhibition.uin or t_exhibition.uin ~= AccountManager:getUin() then
    t_exhibition.init(AccountManager:getUin())
  end
  UIAchievementMgr:Init()
end

function BlockSetHonorFrameCtrl:CloseBtnClicked()
  self:Confirm()
  self.view:Close()
  GetInst("UIManager"):Close("BlockSetHonorFrame")
end

function BlockSetHonorFrameCtrl:Confirm()
  if CurWorld ~= nil then
    local selectId = self.model:GetByKey("NowSelectHonorID")
    local level = self.model:GetByKey("NowSelectHonorLevel")
    local containerMgr = CurWorld:getContainerMgr()
    if containerMgr then
      local pos = self.model:GetIncomingParam()
      local container = containerMgr:getContainer(pos.posX, pos.posY, pos.posZ)
      if container then
        tolua.cast(container, "HonorFrameContainer")
        container:setHonorIdAndLevel(selectId, level)
      end
    end
  end
end

function BlockSetHonorFrameCtrl:HonorFrameShowBtn_OnClick(flag, level, id)
  if flag then
    level = level or this:GetParentFrame():GetClientID()
    id = id or self.model:GetCurOpenAchieveId()
    ShowGameTipsWithoutFilter(GetS(41496))
  else
    level = 0
    id = 0
    ShowGameTipsWithoutFilter(GetS(41497))
  end
  self.model:SetByKey("NowSelectHonorID", id)
  self.model:SetByKey("NowSelectHonorLevel", level)
  self.model:SetCurSelectAchieve(id, level)
  self:CloseBtnClicked()
end

function BlockSetHonorFrameCtrl:SetCurOpenAchieveId(id)
  self.model:SetCurOpenAchieveId(id)
end

function BlockSetHonorFrameCtrl:GetCurSelectAchieve()
  return self.model:GetCurSelectAchieve()
end
