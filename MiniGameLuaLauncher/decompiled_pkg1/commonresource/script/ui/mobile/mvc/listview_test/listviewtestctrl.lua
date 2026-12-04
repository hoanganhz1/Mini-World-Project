local ListViewTestCtrl = Class("ListViewTestCtrl", ClassList.UIBaseCtrl)

function ListViewTestCtrl:Create(param)
  return ClassList.ListViewTestCtrl.new(param)
end

function ListViewTestCtrl:Init(param)
end

function ListViewTestCtrl:Start()
  self:Refresh()
end

function ListViewTestCtrl:Refresh()
  self.model:InitData()
  local datalist = self.model:GetData()
  self.view:freshList(datalist)
end

function ListViewTestCtrl:CloseBtnClicked()
  GetInst("UIManager"):Close("ListViewTest")
end
