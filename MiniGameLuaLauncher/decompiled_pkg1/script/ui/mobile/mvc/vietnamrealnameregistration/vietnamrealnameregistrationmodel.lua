local VietnamRealNameRegistrationModel = Class("VietnamRealNameRegistrationModel", ClassList.UIBaseModel)

function VietnamRealNameRegistrationModel:Create(param)
  return ClassList.VietnamRealNameRegistrationModel.new(param)
end

function VietnamRealNameRegistrationModel:Init(param)
  self.define.title = GetS(16200)
  self.define.viewContents = {
    characterNameTitle = "T\195\170n\194\160trong\194\160game",
    passWordTitle = "M\225\186\173t\194\160kh\225\186\169u",
    nameTitle = "T\195\170n\194\160th\225\186\173t",
    birthDayTitle = "Ng\195\160y\194\160th\195\161ng\194\160n\196\131m\194\160sinh",
    idCardTitle = "S\225\187\145\194\160CMTND/CCCD",
    dateOfIssueTitle = "Ng\195\160y c\225\186\165p",
    placeOfIssueTitle = "N\198\161i c\225\186\165p",
    telephoneTitle = "S\225\187\145\194\160\196\145i\225\187\135n\194\160tho\225\186\161i",
    mailTitle = "Email",
    okBtnTitle = "G\225\187\173i \196\145i",
    exitBtnTitle = "Hu\225\187\183 g\225\187\173i"
  }
  self.data.contents = {
    charactername = "",
    password = "",
    name = "",
    birthday = "",
    idcard = "",
    dateofissue = "",
    placeofissue = "",
    telephone = "",
    mail = ""
  }
end

function VietnamRealNameRegistrationModel:SetCharacterName(name)
  self.data.contents.charactername = name
end

function VietnamRealNameRegistrationModel:GetCharacterName()
  return self.data.contents.charactername
end

function VietnamRealNameRegistrationModel:SetPassWord(password)
  self.data.contents.password = password
end

function VietnamRealNameRegistrationModel:GetPassWord()
  return self.data.contents.password
end

function VietnamRealNameRegistrationModel:SetName(name)
  self.data.contents.name = name
end

function VietnamRealNameRegistrationModel:GetName()
  return self.data.contents.name
end

function VietnamRealNameRegistrationModel:SetBirthDay(birthday)
  self.data.contents.birthday = birthday
end

function VietnamRealNameRegistrationModel:GetBirthDay()
  return self.data.contents.birthday
end

function VietnamRealNameRegistrationModel:SetIdCard(idcard)
  self.data.contents.idcard = idcard
end

function VietnamRealNameRegistrationModel:GetIdCard()
  return self.data.contents.idcard
end

function VietnamRealNameRegistrationModel:SetIdCardDateOfIssue(date)
  self.data.contents.dateofissue = date
end

function VietnamRealNameRegistrationModel:GetIdCardDateOfIssue()
  return self.data.contents.dateofissue
end

function VietnamRealNameRegistrationModel:SetIdCardPlaceOfIssue(place)
  self.data.contents.placeofissue = place
end

function VietnamRealNameRegistrationModel:GetIdCardPlaceOfIssue()
  return self.data.contents.placeofissue
end

function VietnamRealNameRegistrationModel:SetTelephone(phone)
  self.data.contents.telephone = phone
end

function VietnamRealNameRegistrationModel:GetTelephone()
  return self.data.contents.telephone
end

function VietnamRealNameRegistrationModel:SetMailAddress(mail)
  self.data.contents.mail = mail
end

function VietnamRealNameRegistrationModel:GetMailAddress()
  return self.data.contents.mail
end
