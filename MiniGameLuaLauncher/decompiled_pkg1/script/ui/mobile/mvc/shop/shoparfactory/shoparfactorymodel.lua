local ShopARFactoryModel = Class("ShopARFactoryModel", ClassList.UIBaseModel)

function ShopARFactoryModel:Create(param)
  return ClassList.ShopARFactoryModel.new(param)
end

function ShopARFactoryModel:Init()
  self.data.selectIndex = 0
  self.data.selectIndexs = {}
  self.data.isOpenAnim = true
  self.data.curPageIndex = self.define.minPageIndex
  self.data.saveBluePrintFlag = true
  self.data.m_ARcameraHelpMode = 0
  self.data.m_nPhotographMode = 0
  self.data.curSeatId = 0
  self.data.m_nAnimKey = {
    0,
    0,
    0
  }
  self.data.havaMiniP = true
  self.data.importMiniPnums = 0
  self.data.importMiniData = nil
  self.data.MiniPEntryMode = false
end

function ShopARFactoryModel:SetSelectIndex(index)
  self.data.selectIndex = index
  self.data.selectIndexs = {}
  local maxPageIndex = #self.define.pageList
  if self.data.selectIndex == 1 then
    self.data.selectIndexs = {
      maxPageIndex,
      self.data.selectIndex,
      self.data.selectIndex + 1
    }
  elseif self.data.selectIndex > 1 and self.data.selectIndex <= maxPageIndex - 1 then
    self.data.selectIndexs = {
      self.data.selectIndex - 1,
      self.data.selectIndex,
      self.data.selectIndex + 1
    }
  elseif self.data.selectIndex == maxPageIndex then
    self.data.selectIndexs = {
      self.data.selectIndex - 1,
      self.data.selectIndex,
      1
    }
  end
end

function ShopARFactoryModel:GetSelectIndex()
  return self.data.selectIndex, self.data.selectIndexs
end

function ShopARFactoryModel:SetIsOpenAnim(isOpenAnim)
  self.data.isOpenAnim = isOpenAnim
end

function ShopARFactoryModel:GetIsOpenAnim()
  return self.data.isOpenAnim
end

function ShopARFactoryModel:CheckMiniPBinding()
  return AccountManager.account.leveldb and AccountManager.account.leveldb.bindcreator
end

function ShopARFactoryModel:GetCurPageIndex()
  return self.data.curPageIndex
end

function ShopARFactoryModel:SetCurPageIndex(curPageIndex)
  self.data.curPageIndex = curPageIndex
end

function ShopARFactoryModel:GetSaveBluePrintFlag()
  return self.data.saveBluePrintFlag
end

function ShopARFactoryModel:SetSaveBluePrintFlag(flag)
  self.data.saveBluePrintFlag = flag
end

function ShopARFactoryModel:GetTextureName(seatID)
  return "arskin_" .. AccountManager:getUin() .. "_" .. seatID .. ".png_"
end

function ShopARFactoryModel:GetARcameraHelpMode()
  return self.data.m_ARcameraHelpMode
end

function ShopARFactoryModel:SetARcameraHelpMode(modeId)
  self.data.m_ARcameraHelpMode = modeId
end

function ShopARFactoryModel:SetPhotographMode(nMode)
  self.data.m_nPhotographMode = nMode
end

function ShopARFactoryModel:GetPhotographMode()
  return self.data.m_nPhotographMode
end

function ShopARFactoryModel:SetCurSeatId(seatID)
  self.data.curSeatId = seatID
end

function ShopARFactoryModel:GetCurSeatId()
  return self.data.curSeatId
end

function ShopARFactoryModel:SetCurAnimId(id, animId)
  self.data.m_nAnimKey[id] = animId
  setkv("shoparfactory_animid", self.data.m_nAnimKey)
end

function ShopARFactoryModel:GetCurAnimId(id)
  local cache = getkv("shoparfactory_animid")
  if cache then
    self.data.m_nAnimKey = cache
  else
    self.data.m_nAnimKey = {
      0,
      0,
      0
    }
  end
  local animId = self.data.m_nAnimKey[id] or 0
  return animId
end

function ShopARFactoryModel:GetAnimIdList()
  local cache = getkv("shoparfactory_animid")
  if cache then
    self.data.m_nAnimKey = cache
  else
    self.data.m_nAnimKey = {
      0,
      0,
      0
    }
  end
  return self.data.m_nAnimKey
end

function ShopARFactoryModel:GetMiniPnums()
  return self.data.importMiniPnums
end

function ShopARFactoryModel:SetMiniPImportData(ret)
  if ret and ret.data then
    self.data.importMiniPnums = #ret.data
    self.data.importMiniData = ret.data
  end
end

function ShopARFactoryModel:GetMiniPImportData()
  if self.data.importMiniData then
    return self.data.importMiniData
  end
  return nil
end

function ShopARFactoryModel:SetMiniPEntryMode(flag)
  self.data.MiniPEntryMode = flag
end

function ShopARFactoryModel:GetMiniPEntryMode()
  return self.data.MiniPEntryMode
end
