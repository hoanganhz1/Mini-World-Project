local ArchiveDownloadView = Class("ArchiveDownloadView", ClassList.UIBaseView)

function ArchiveDownloadView:Create(param)
  return ClassList.ArchiveDownloadView.new(param)
end

function ArchiveDownloadView:Init()
  self.funcBtn = getglobal("ArchiveDownloadFuncBtn")
  self.confirmFrame = getglobal("ArchiveDownloadConfirmFrame")
  self.confirmFuncBtn = getglobal("ArchiveDownloadConfirmFrameLeftBtn")
  self.desc = getglobal("ArchiveDownloadConfirmFrameDesc")
  self.tip = getglobal("ArchiveDownloadTip")
  self.desc:SetText("\229\134\141\231\173\137\231\173\137\239\188\140\230\136\152\230\150\151\233\169\172\228\184\138\229\176\177\229\135\134\229\164\135\229\165\189\228\186\134\239\188\129")
  self.tip:SetText("\230\136\152\230\150\151\233\169\172\228\184\138\229\188\128\229\167\139\239\188\129")
end
