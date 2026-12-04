local MiniWorksCommendDetailView = Class("MiniWorksCommendDetailView", ClassList.UIBaseView)

function MiniWorksCommendDetailView:Create(param)
  return ClassList.MiniWorksCommendDetailView.new(param)
end

function MiniWorksCommendDetailView:Init()
  self.listview = getglobal("MiniWorksCommendDetailList")
  self.filtertxt = getglobal("MiniWorksCommendDetailTopFrameFilterBtnType")
  self.sorttxt = getglobal("MiniWorksCommendDetailTopFrameSortBtnType")
  self.arrowup = getglobal("MiniWorksCommendDetailTopFrameAscDesOrderBtnUp")
  self.arrowdown = getglobal("MiniWorksCommendDetailTopFrameAscDesOrderBtnDown")
end

function MiniWorksCommendDetailView:InitFrame()
  self:SetAscDesStatus(false)
end

function MiniWorksCommendDetailView:SetListDealMsg(b)
  self.listview:setDealMsg(b)
end

function MiniWorksCommendDetailView:SetFilterTxt(sorttxt)
  if sorttxt then
    self.sorttxt:SetText(sorttxt)
  end
end

function MiniWorksCommendDetailView:GetFilterFontString()
  return self.filtertxt
end

function MiniWorksCommendDetailView:SetAscDesStatus(bUp)
  self.arrowup:SetGray(not bUp)
  self.arrowdown:SetGray(bUp)
end

function MiniWorksCommendDetailView:GetListRealSize()
  return self.listview:GetRealWidth2(), self.listview:GetRealHeight2()
end

function MiniWorksCommendDetailView:GetList()
  return self.listview
end
