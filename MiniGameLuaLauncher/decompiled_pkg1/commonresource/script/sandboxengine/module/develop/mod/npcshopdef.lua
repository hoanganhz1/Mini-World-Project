local npcshopdef = Class("npcshopdef")

function npcshopdef:Init(param)
  self._cptr = param
end

function npcshopdef:parseObj(modpkg, jstab, filename, type, shopname)
  local mod = modpkg._cptr
  self._cptr = nil
  if jstab.property then
    local data = jstab.property
    self._cptr = GameMod:createNpcShopDef()
    if not self._cptr then
      return false
    end
    if data.iShopID then
      self._cptr.iShopID = data.iShopID
    end
    self._cptr.EnglishName = data.EnglishName or filename
    if data.sInnerKey then
      self._cptr.sInnerKey = data.sInnerKey
      if mod:isExportMod() then
        local actorid = math.floor(self._cptr.iShopID / 100)
        if mod:getIsCCModType(CCModType_LibPool) == true and actorid > USER_MOD_NEWID_BASE or mod:getIsCCModType(CCModType_LibPool) == false then
          actorid = ModMgr:getExPortInnerId(data.sInnerKey, actorid)
          self._cptr.iShopID = actorid * 100 + self._cptr.iShopID % 100
        end
      end
    end
    self:parseShopAttr(data, shopname)
  end
  return true
end

function npcshopdef:parseShopAttr(data, shopname)
  if data.iShopID then
    self._cptr.iShopID = data.iShopID
  end
  if data.sShopName then
    self._cptr.sShopName = DefMgr:filterString(data.sShopName)
  end
  if data.sShopDesc then
    self._cptr.sShopDesc = DefMgr:filterString(data.sShopDesc)
  end
  if shopname then
    local shopmodname = shopname .. "property_sShopName"
    self._cptr.sShopName = WorldStringTranslateMgr:getTransStrByKey(TRANSLATE_TYPE_MOD, shopmodname, self._cptr.sShopName)
    local shopmoddesc = shopname .. "property_sShopDesc"
    self._cptr.sShopDesc = WorldStringTranslateMgr:getTransStrByKey(TRANSLATE_TYPE_MOD, shopmoddesc, self._cptr.sShopDesc)
  end
  if data.shopItemMap then
    local arr = data.shopItemMap
    local iSkuID = 0
    for i = 1, #arr do
      local tab = arr[i]
      if tab.iSkuID then
        iSkuID = tab.iSkuID
        local iItemID = tab.iItemID or 0
        local iOnceBuyNum = tab.iOnceBuyNum or 0
        local iMaxCanBuyCount = tab.iMaxCanBuyCount or 0
        local iRefreshDuration = tab.iRefreshDuration or 0
        local iStarNum = tab.iStarNum or 0
        local iCostItemInfo1 = tab.iCostItemInfo1 or 0
        local iCostItemInfo2 = tab.iCostItemInfo2 or 0
        local iShowAD = tab.iShowAD or 0
        self._cptr:pushNpcShopItemDef(iSkuID, iItemID, iOnceBuyNum, iMaxCanBuyCount, iRefreshDuration, iStarNum, iCostItemInfo1, iCostItemInfo2, iShowAD)
      end
    end
  end
end

function npcshopdef:UpdateEditAttr(cptr, mod, jstab, itype, isnewplugin)
  if not cptr or not mod then
    return
  end
  self._cptr = cptr
  if jstab.property then
    local data = jstab.property
    self._cptr:clear()
    self:parseShopAttr(data)
  end
end
