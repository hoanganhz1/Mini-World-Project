local HolographicCartoonCtrl = Class("HolographicCartoonCtrl", ClassList.UIBaseCtrl)

function HolographicCartoonCtrl:Create(param)
  return ClassList.HolographicCartoonCtrl.new(param)
end

function HolographicCartoonCtrl:Init(param)
  self.define.images = {
    {
      path = "ui/mobile/texture0/bigtex/IPcomic_01.png",
      stip = GetS(2121)
    },
    {
      path = "ui/mobile/texture0/bigtex/IPcomic_02.png",
      stip = GetS(2122)
    },
    {
      path = "ui/mobile/texture0/bigtex/IPcomic_03.png",
      stip = GetS(2123)
    },
    {
      path = "ui/mobile/texture0/bigtex/IPcomic_04.png",
      stip = GetS(2124)
    },
    {
      path = "ui/mobile/texture0/bigtex/IPcomic_05.png",
      stip = GetS(2125)
    },
    {
      path = "ui/mobile/texture0/bigtex/IPcomic_06.png",
      stip = GetS(2131)
    },
    {
      path = "ui/mobile/texture0/bigtex/IPcomic_07.png",
      stip = GetS(2132)
    },
    {
      path = "ui/mobile/texture0/bigtex/IPcomic_08.png",
      stip = GetS(2133)
    },
    {
      path = "ui/mobile/texture0/bigtex/IPcomic_09.png",
      stip = GetS(2134)
    }
  }
  self.define.currentImageIndex = 1
end

function HolographicCartoonCtrl:Start()
  print("\231\172\172\228\184\128\230\172\161\230\137\147\229\188\128\231\149\140\233\157\162\233\156\128\232\166\129\229\164\132\231\144\134\231\154\132\229\183\165\228\189\156")
end

function HolographicCartoonCtrl:Refresh()
  print("\230\175\143\230\172\161\230\137\147\229\188\128\231\149\140\233\157\162\233\156\128\232\166\129\229\164\132\231\144\134\231\154\132\229\183\165\228\189\156")
  self.define.currentImageIndex = #self.define.images
  self.view:RefreshView()
  if ClientCurGame then
    ClientCurGame:setOperateUI(true)
  end
end

function HolographicCartoonCtrl:Reset()
  if ClientCurGame then
    ClientCurGame:setOperateUI(false)
  end
end

function HolographicCartoonCtrl:HandleEvent()
  local eventData = GameEventQue:getCurEvent()
  local eventName = arg1
end

function HolographicCartoonCtrl:CloseBtnClicked()
  GetInst("UIManager"):Close(self.define.uiName)
end

function HolographicCartoonCtrl:CartoonBtnClicked()
  local id = this:GetClientID()
  local ntotal = #self.define.images
  if id == 1 then
    self.define.currentImageIndex = (self.define.currentImageIndex - 1) % ntotal
    if self.define.currentImageIndex == 0 then
      self.define.currentImageIndex = ntotal
    end
    self.view:RefreshView()
  elseif id == 2 then
    local n = self.define.currentImageIndex % ntotal + 1
    GetInst("UIManager"):Open("HolographicFullScreen", {
      images = self.define.images,
      selected = n
    })
  elseif id == 3 then
    self.define.currentImageIndex = self.define.currentImageIndex % ntotal + 1
    self.view:RefreshView()
  end
end
