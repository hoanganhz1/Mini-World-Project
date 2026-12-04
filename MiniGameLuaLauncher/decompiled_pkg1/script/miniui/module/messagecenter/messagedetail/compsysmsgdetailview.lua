local CompSysMsgDetailView = Class("CompSysMsgDetailView", ClassList.UIBaseView)

function CompSysMsgDetailView:Create(param)
  return ClassList.CompSysMsgDetailView.new(param)
end

function CompSysMsgDetailView:Init(param)
  self.super:Init(param)
end

function CompSysMsgDetailView:InitView()
end

function CompSysMsgDetailView:SetDetailView(channel, data)
  self.widgets.imgCtl:setSelectedIndex(0)
  self.widgets.gotoCtl:setSelectedIndex(0)
  if data.extra then
    local content = GenerateUBBStr_old(data.content)
    if data.extra.body then
      content = GenerateUBBStr_old(data.extra.body)
    end
    self.widgets.contentText:setText(content)
    local jumpInfo = data.extra.jump
    if data.extra.mail_id then
      if jumpInfo and next(jumpInfo) and jumpInfo.jump_to and jumpInfo.jump_to ~= "" then
        local jumpto = jumpInfo.jump_to
        self.widgets.gotoCtl:setSelectedIndex(1)
        if tonumber(jumpto) == 460 then
          self.widgets.gotoCtl:setSelectedIndex(2)
        end
      end
    elseif jumpInfo and next(jumpInfo) then
      local jumpto = jumpInfo.jump_to
      if jumpto and jumpto ~= "" and jumpto ~= 0 then
        self.widgets.gotoCtl:setSelectedIndex(1)
      end
    end
    if jumpInfo and next(jumpInfo) then
      if jumpInfo.image and jumpInfo.image ~= "" then
        local image = jumpInfo.image
        self.widgets.imgCtl:setSelectedIndex(1)
        GetInst("MessageCenterDataMgr"):SetUrlTexture(image, function(path)
          if tolua.isnull(self.widgets.loader) then
            return
          end
          self.widgets.loader:setURL(path)
        end)
      end
      if jumpInfo.jump_name and jumpInfo.jump_name ~= "" then
        self.widgets.btnGoto:setTitle(jumpInfo.jump_name)
      end
    end
  end
end
