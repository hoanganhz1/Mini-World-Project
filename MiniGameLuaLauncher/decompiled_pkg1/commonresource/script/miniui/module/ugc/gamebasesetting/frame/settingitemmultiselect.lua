local SettingItemMultiSelect = ClassEx("SettingItemMultiSelect", ClassList.SettingItemBase)

function SettingItemMultiSelect:Init(param)
  self:Refresh()
end

function SettingItemMultiSelect:Refresh()
  if not self.root or self.config then
  end
end
