local MiniWorksTemplateCtrl = Class("MiniWorksTemplateCtrl", ClassList.UIBaseCtrl)

function MiniWorksTemplateCtrl:Create(param)
  return ClassList.MiniWorksTemplateCtrl.new(param)
end

function MiniWorksTemplateCtrl:Init(param)
  self.define.FilterName = {
    GetS(9210),
    GetS(4702),
    GetS(4703),
    GetS(4704),
    GetS(4705),
    GetS(4706),
    GetS(4707),
    GetS(4708),
    GetS(7570)
  }
  self.define.SortName = {
    GetS(3852),
    GetS(3845),
    GetS(3846),
    GetS(3847)
  }
  self.define.MaxMapCount = 20
end

function MiniWorksTemplateCtrl:Start()
end

function MiniWorksTemplateCtrl:Refresh()
  self:UpdateFilter(1, 1)
end

function MiniWorksTemplateCtrl:Reset()
end

function MiniWorksTemplateCtrl:Show()
end

function MiniWorksTemplateCtrl:Hide()
end

function MiniWorksTemplateCtrl:UpdateFilter(lable, order)
  self.model:SetByKey("CurLable", lable)
  self.model:SetByKey("CurOrder", order)
  self.view:UpdateFilter(lable, order)
  self:ReqMapList()
end

function MiniWorksTemplateCtrl:FilterBtnClicked()
  local curLable = self.model:GetByKey("CurLable")
  local curOrder = self.model:GetByKey("CurOrder")
  ShowArchiveFilterFrame(curLable, curOrder, mapservice.chosenOrderNames, 1)
end

function MiniWorksTemplateCtrl:SortBtnClicked()
  local curLable = self.model:GetByKey("CurLable")
  local curOrder = self.model:GetByKey("CurOrder")
  ShowArchiveFilterFrame(curLable, curOrder, mapservice.chosenOrderNames, 2)
end

function MiniWorksTemplateCtrl:RefreshBtnClicked()
  self:ReqMapList()
end

function MiniWorksTemplateCtrl:ReqMapList()
  local lable = self.model:GetByKey("CurLable")
  local order = self.model:GetByKey("CurOrder")
  GetInst("MiniWorksService"):ReqTemplateData(100 + lable, order)
end

function MiniWorksTemplateCtrl:RespMapList()
  local maplist = GetInst("MiniWorksService"):GetDataWithKey("templateMaps") or {}
  self.view:UpdateMapList(maplist)
end
