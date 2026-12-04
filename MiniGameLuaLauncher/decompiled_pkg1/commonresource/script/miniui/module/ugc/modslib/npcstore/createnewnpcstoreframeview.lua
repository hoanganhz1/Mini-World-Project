local CreateNewNPCStoreFrameView = ClassEx("CreateNewNPCStoreFrameView", ClassList.UIBaseView)

function CreateNewNPCStoreFrameView:Create(param)
  return ClassList.CreateNewNPCStoreFrameView.new(param)
end

function CreateNewNPCStoreFrameView:Init()
  self.root:makeFullScreen()
  self.root:SetFrameStrata(FS_MEDIUM)
  self.root:SetFrameLevel(2500)
end

function CreateNewNPCStoreFrameView:SetTitle(title)
  self.widgets.title:setText(title)
end

function CreateNewNPCStoreFrameView:SetNewBtnTitle(title)
  self.widgets.newBtn:setTitle(title)
end
