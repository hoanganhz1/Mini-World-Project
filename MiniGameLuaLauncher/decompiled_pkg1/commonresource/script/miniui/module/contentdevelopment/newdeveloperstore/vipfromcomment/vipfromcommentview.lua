local VipFromCommentView = Class("VipFromCommentView", ClassList.UIBaseView)

function VipFromCommentView:Create(param)
  return ClassList.VipFromCommentView.new(param)
end

function VipFromCommentView:Init(param)
  self.super:Init(param)
end

function VipFromCommentView:InitView()
  self.widgets.ctrl = self.root:getChild("n0"):getController("c1")
  self.widgets.vipitemCtrl = self.widgets.vipitem:getController("c1")
  self.widgets.labectrl = self.widgets.vipitem:getChild("n3"):getController("c1")
  self.widgets.UpdownButton = self.widgets.vipitem:getChild("n2")
  self.widgets.UpdownButtonText = self.widgets.UpdownButton:getChild("n4")
  self.widgets.tablename = self.widgets.viptab:getChild("name")
  self.widgets.tablename:setText(GetS(23061))
  self.widgets.vipitemUpload = self.widgets.vipitem:getChild("n2")
end

function VipFromCommentView:SetParam(param)
  self.widgets.viptab:setSelected(true)
  local vipinfo = param.Vipinfo
  if next(vipinfo) ~= nil then
    self.widgets.ctrl:setSelectedIndex(1)
    if vipinfo.state then
      self.widgets.vipitemCtrl:setSelectedIndex(vipinfo.state - 1)
      if vipinfo.state == 1 then
        self.widgets.UpdownButton:setGrayed(true)
        self.widgets.labectrl:setSelectedIndex(0)
      else
        if vipinfo.state == 3 then
          self.widgets.labectrl:setSelectedIndex(1)
        end
        self.widgets.UpdownButton:setGrayed(false)
      end
    else
      self.widgets.UpdownButton:setGrayed(false)
      self.widgets.vipitemCtrl:setSelectedIndex(1)
    end
    self:UpdateUpdownType(vipinfo.updown)
  else
    self.widgets.ctrl:setSelectedIndex(0)
  end
end

function VipFromCommentView:UpdateUpdownType(updown)
  if updown == 1 then
    GetInst("NewDeveloperStoreInterface"):VipSetReport("VIPManageOFF", "view")
    self.widgets.UpdownButtonText:setText(GetS(23087))
  else
    self.widgets.UpdownButtonText:setText(GetS(23086))
    GetInst("NewDeveloperStoreInterface"):VipSetReport("VIPManageON", "view")
  end
end
