--==================================================
-- ⚡ 올인원 통합 멀티 툴 (타겟 소환 높이 분리 + 블랙홀 높이 통일 + 자동 파트 탐지 + 스캔 파트 마찰력 + 번아웃 + 에어 서스펜션 + 높이 숫자오프셋 + 서스펜션 강도)
--==================================================

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local LocalPlayer = Players.LocalPlayer

local playerGui = LocalPlayer:WaitForChild("PlayerGui")
local parentContainer = nil
pcall(function()
	parentContainer = game:GetService("CoreGui")
end)
if not parentContainer then
	parentContainer = playerGui
end

-- 기존 중복 GUI 확실하게 정리
local duplicateNames = {
	"MultiToolGUI", "PartSmasherGUI", "99MobileSpectator",
	"MiniSpeedGUI", "PartBlackHoleGui", "MultiToolGUI_V3", "BLACK_HOLE_V3_GUI",
	"CarGripControllerGui"
}
for _, container in ipairs({parentContainer, playerGui}) do
	if container then
		for _, name in ipairs(duplicateNames) do
			local old = container:FindFirstChild(name)
			if old then old:Destroy() end
		end
	end
end

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "MultiToolGUI"
screenGui.ResetOnSpawn = false
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.Parent = parentContainer

-- 💾 설정 저장 및 불러오기 시스템 변수
local configFileName = "MultiTool_Config.json"
local dragLocked = false

-- 🔘 화면 왼쪽에 띄워둘 미니 토글 버튼 (크기 46x46)
local miniToggleBtn = Instance.new("TextButton")
miniToggleBtn.Size = UDim2.fromOffset(46, 46)
miniToggleBtn.Position = UDim2.new(0, 10, 0.4, 0)
miniToggleBtn.Text = "⚡"
miniToggleBtn.TextColor3 = Color3.new(1, 1, 1)
miniToggleBtn.BackgroundColor3 = Color3.fromRGB(45, 45, 55)
miniToggleBtn.TextSize = 20
miniToggleBtn.Font = Enum.Font.GothamBold
miniToggleBtn.Active = true
miniToggleBtn.Parent = screenGui
Instance.new("UICorner", miniToggleBtn).CornerRadius = UDim.new(0, 10)

-- 🖥️ 메인 프레임 (가로 380, 세로 392)
local frame = Instance.new("Frame")
frame.Size = UDim2.fromOffset(380, 392)
frame.Position = UDim2.new(0.5, -190, 0.4, -196)
frame.BackgroundColor3 = Color3.fromRGB(28, 28, 35)
frame.BorderSizePixel = 0
frame.Active = true
frame.Visible = true
frame.Parent = screenGui
Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 8)

-- 입력 필드들을 나중에 참조하기 위해 전역 선언
local speedBox, distInput, orbitInput, partRotInput, scanRangeInput, autoScanIntervalInput, pullForceInput, blackHoleHeightInput, targetSummonHeightInput, smashSpeedInput, smashPowerInput, fbSpeedInput, fbDistInput, frictionBox, airOffsetBox, suspStrengthBox

local function createSectionHeader(posX, posY, width, text)
	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(0, width, 0, 14)
	lbl.Position = UDim2.new(0, posX, 0, posY)
	lbl.Text = text
	lbl.TextColor3 = Color3.fromRGB(130, 180, 255)
	lbl.Font = Enum.Font.GothamBold
	lbl.TextSize = 8
	lbl.BackgroundTransparency = 1
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.Parent = frame
	return lbl
end

local function createInputRow(posX, posY, width, labelText, defaultText)
	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(0, 85, 0, 16)
	lbl.Position = UDim2.new(0, posX, 0, posY)
	lbl.Text = labelText
	lbl.TextColor3 = Color3.fromRGB(200, 200, 200)
	lbl.Font = Enum.Font.Gotham
	lbl.TextSize = 8
	lbl.BackgroundTransparency = 1
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.Parent = frame

	local box = Instance.new("TextBox")
	box.Size = UDim2.new(0, width - 85, 0, 16)
	box.Position = UDim2.new(0, posX + 85, 0, posY)
	box.Text = defaultText
	box.BackgroundColor3 = Color3.fromRGB(48, 48, 58)
	box.TextColor3 = Color3.fromRGB(255, 255, 255)
	box.Font = Enum.Font.GothamBold
	box.TextSize = 9
	box.ClearTextOnFocus = false
	box.Parent = frame
	Instance.new("UICorner", box).CornerRadius = UDim.new(0, 3)
	return box, lbl
end

-- ================= [왼쪽 칸] 스피드 & 블랙홀 & 자동탐지 =================
createSectionHeader(10, 22, 115, "🏃 이동 속도")
speedBox = createInputRow(10, 38, 115, "• 속도:", "32")
speedBox.Size = UDim2.new(0, 115 - 45, 0, 16)
speedBox.Position = UDim2.new(0, 45, 0, 38)

local speedToggle = Instance.new("TextButton")
speedToggle.Size = UDim2.new(0, 115, 0, 18)
speedToggle.Position = UDim2.new(0, 10, 0, 56)
speedToggle.BackgroundColor3 = Color3.fromRGB(170, 55, 55)
speedToggle.Text = "스피드: OFF"
speedToggle.TextColor3 = Color3.new(1, 1, 1)
speedToggle.TextSize = 8
speedToggle.Font = Enum.Font.GothamBold
speedToggle.Parent = frame
Instance.new("UICorner", speedToggle).CornerRadius = UDim.new(0, 3)

createSectionHeader(10, 78, 115, "🕳️ 파트 블랙홀 설정")

distInput = createInputRow(10, 94, 115, "• 거리:", "10")
orbitInput = createInputRow(10, 112, 115, "• 공전속도:", "25")
partRotInput = createInputRow(10, 130, 115, "• 자전속도:", "20")
scanRangeInput = createInputRow(10, 148, 115, "• 스캔스터드:", "10")

local scanBtn = Instance.new("TextButton")
scanBtn.Size = UDim2.new(0, 55, 0, 18)
scanBtn.Position = UDim2.new(0, 10, 0, 170)
scanBtn.Text = "🔍 스캔"
scanBtn.TextColor3 = Color3.new(1, 1, 1)
scanBtn.BackgroundColor3 = Color3.fromRGB(70, 130, 180)
scanBtn.Font = Enum.Font.GothamBold
scanBtn.TextSize = 8
scanBtn.Parent = frame
Instance.new("UICorner", scanBtn).CornerRadius = UDim.new(0, 3)

local lockPosBtn = Instance.new("TextButton")
lockPosBtn.Size = UDim2.new(0, 56, 0, 18)
lockPosBtn.Position = UDim2.new(0, 69, 0, 170)
lockPosBtn.Text = "📌 고정OFF"
lockPosBtn.TextColor3 = Color3.new(1, 1, 1)
lockPosBtn.BackgroundColor3 = Color3.fromRGB(120, 120, 130)
lockPosBtn.Font = Enum.Font.GothamBold
lockPosBtn.TextSize = 8
lockPosBtn.Parent = frame
Instance.new("UICorner", lockPosBtn).CornerRadius = UDim.new(0, 3)

local blackHoleToggle = Instance.new("TextButton")
blackHoleToggle.Size = UDim2.new(0, 115, 0, 20)
blackHoleToggle.Position = UDim2.new(0, 10, 0, 192)
blackHoleToggle.Text = "🕳️ 블랙홀 가동 (OFF)"
blackHoleToggle.TextColor3 = Color3.new(1, 1, 1)
blackHoleToggle.BackgroundColor3 = Color3.fromRGB(180, 70, 70)
blackHoleToggle.Font = Enum.Font.GothamBold
blackHoleToggle.TextSize = 8
blackHoleToggle.Parent = frame
Instance.new("UICorner", blackHoleToggle).CornerRadius = UDim.new(0, 3)

-- 🔄 자동 파트 탐지 주기(초) 입력칸 & 토글 버튼
local autoScanLabel
autoScanIntervalInput, autoScanLabel = createInputRow(10, 216, 115, "• 탐지주기(초):", "0.1")
autoScanIntervalInput.Size = UDim2.new(0, 115 - 65, 0, 16)
autoScanIntervalInput.Position = UDim2.new(0, 75, 0, 216)
autoScanLabel.Size = UDim2.new(0, 65, 0, 16)

local autoScanToggle = Instance.new("TextButton")
autoScanToggle.Size = UDim2.new(0, 115, 0, 18)
autoScanToggle.Position = UDim2.new(0, 10, 0, 236)
autoScanToggle.Text = "🔄 자동스캔: OFF"
autoScanToggle.TextColor3 = Color3.new(1, 1, 1)
autoScanToggle.BackgroundColor3 = Color3.fromRGB(170, 55, 55)
autoScanToggle.Font = Enum.Font.GothamBold
autoScanToggle.TextSize = 8
autoScanToggle.Parent = frame
Instance.new("UICorner", autoScanToggle).CornerRadius = UDim.new(0, 3)

local pullForceLabel
pullForceInput, pullForceLabel = createInputRow(10, 257, 115, "• 끌기강도:", "22")
pullForceInput.Size = UDim2.new(0, 115 - 55, 0, 16)
pullForceInput.Position = UDim2.new(0, 65, 0, 257)
pullForceLabel.Size = UDim2.new(0, 55, 0, 16)


-- ================= [오른쪽 칸] 타겟 선택 & 관전 & 액션 버튼들 =================
createSectionHeader(135, 25, 235, "🎯 타겟 선택 (클릭시 관전 동시 적용)")

local refreshBtn = Instance.new("TextButton")
refreshBtn.Size = UDim2.new(0, 235, 0, 16)
refreshBtn.Position = UDim2.new(0, 135, 0, 41)
refreshBtn.Text = "🔄 플레이어 목록 갱신"
refreshBtn.TextColor3 = Color3.new(1, 1, 1)
refreshBtn.BackgroundColor3 = Color3.fromRGB(90, 110, 140)
refreshBtn.Font = Enum.Font.GothamBold
refreshBtn.TextSize = 8
refreshBtn.Parent = frame
Instance.new("UICorner", refreshBtn).CornerRadius = UDim.new(0, 3)

local playerScroll = Instance.new("ScrollingFrame")
playerScroll.Size = UDim2.new(0, 235, 0, 48)
playerScroll.Position = UDim2.new(0, 135, 0, 59)
playerScroll.BackgroundColor3 = Color3.fromRGB(38, 38, 46)
playerScroll.BorderSizePixel = 0
playerScroll.ScrollBarThickness = 3
playerScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
playerScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
playerScroll.Parent = frame
Instance.new("UICorner", playerScroll).CornerRadius = UDim.new(0, 4)

local listLayout = Instance.new("UIListLayout")
listLayout.Padding = UDim.new(0, 2)
listLayout.Parent = playerScroll

local targetLabel = Instance.new("TextLabel")
targetLabel.Size = UDim2.new(0, 235, 0, 14)
targetLabel.Position = UDim2.new(0, 135, 0, 110)
targetLabel.Text = "🎯 타겟/관전: 없음"
targetLabel.TextColor3 = Color3.fromRGB(255, 200, 100)
targetLabel.Font = Enum.Font.GothamBold
targetLabel.TextSize = 8
targetLabel.BackgroundTransparency = 1
targetLabel.TextXAlignment = Enum.TextXAlignment.Left
targetLabel.Parent = frame

blackHoleHeightInput = createInputRow(135, 126, 235, "• 블랙홀 높이(Y):", "4")
targetSummonHeightInput = createInputRow(135, 144, 235, "• 타겟소환높이(Y):", "30")
smashSpeedInput = createInputRow(135, 162, 235, "• 왕복 속도 (Hz):", "8")
smashPowerInput = createInputRow(135, 180, 235, "• 찍는 강도 (힘):", "150")
fbSpeedInput = createInputRow(135, 198, 235, "• 앞뒤속도 (Hz):", "5")
fbDistInput = createInputRow(135, 216, 235, "• 앞뒤거리 (스터드):", "10")

local summonBtn = Instance.new("TextButton")
summonBtn.Size = UDim2.new(0, 74, 0, 18)
summonBtn.Position = UDim2.new(0, 135, 0, 236)
summonBtn.Text = "⬆️ 머리위소환"
summonBtn.TextColor3 = Color3.new(1, 1, 1)
summonBtn.BackgroundColor3 = Color3.fromRGB(140, 90, 180)
summonBtn.Font = Enum.Font.GothamBold
summonBtn.TextSize = 8
summonBtn.Parent = frame
Instance.new("UICorner", summonBtn).CornerRadius = UDim.new(0, 3)

local frontBackBtn = Instance.new("TextButton")
frontBackBtn.Size = UDim2.new(0, 74, 0, 18)
frontBackBtn.Position = UDim2.new(0, 212, 0, 236)
frontBackBtn.Text = "↔️ 앞뒤왕복"
frontBackBtn.TextColor3 = Color3.new(1, 1, 1)
frontBackBtn.BackgroundColor3 = Color3.fromRGB(60, 140, 180)
frontBackBtn.Font = Enum.Font.GothamBold
frontBackBtn.TextSize = 8
frontBackBtn.Parent = frame
Instance.new("UICorner", frontBackBtn).CornerRadius = UDim.new(0, 3)

local smashBtn = Instance.new("TextButton")
smashBtn.Size = UDim2.new(0, 79, 0, 18)
smashBtn.Position = UDim2.new(0, 289, 0, 236)
smashBtn.Text = "🔨 내리찍기"
smashBtn.TextColor3 = Color3.new(1, 1, 1)
smashBtn.BackgroundColor3 = Color3.fromRGB(180, 60, 60)
smashBtn.Font = Enum.Font.GothamBold
smashBtn.TextSize = 8
smashBtn.Parent = frame
Instance.new("UICorner", smashBtn).CornerRadius = UDim.new(0, 3)

local targetBlackHoleBtn = Instance.new("TextButton")
targetBlackHoleBtn.Size = UDim2.new(0, 233, 0, 18)
targetBlackHoleBtn.Position = UDim2.new(0, 135, 0, 257)
targetBlackHoleBtn.Text = "🌀 타겟 플레이어 위치 블랙홀 소환 (OFF)"
targetBlackHoleBtn.TextColor3 = Color3.new(1, 1, 1)
targetBlackHoleBtn.BackgroundColor3 = Color3.fromRGB(80, 120, 180)
targetBlackHoleBtn.Font = Enum.Font.GothamBold
targetBlackHoleBtn.TextSize = 8
targetBlackHoleBtn.Parent = frame
Instance.new("UICorner", targetBlackHoleBtn).CornerRadius = UDim.new(0, 3)


-- ================= [하단 신규 칸] 스캔 파트 마찰력 + 번아웃 + 에어 서스펜션 + 서스펜션 강도 =================
createSectionHeader(10, 279, 360, "🧊 스캔 파트 마찰력 (슬라이더: 0.00~2.00 / 숫자칸: 2.00 초과 입력 가능)")

local carGripToggle = Instance.new("TextButton")
carGripToggle.Size = UDim2.new(0, 74, 0, 18)
carGripToggle.Position = UDim2.new(0, 10, 0, 296)
carGripToggle.Text = "🧊 마찰력: OFF"
carGripToggle.TextColor3 = Color3.new(1, 1, 1)
carGripToggle.BackgroundColor3 = Color3.fromRGB(170, 55, 55)
carGripToggle.Font = Enum.Font.GothamBold
carGripToggle.TextSize = 8
carGripToggle.Parent = frame
Instance.new("UICorner", carGripToggle).CornerRadius = UDim.new(0, 3)

-- 기본 슬라이더 바 (범위 0.00 ~ 2.00, 기본값 0.50 -> 0.25)
local gripSliderBg = Instance.new("Frame")
gripSliderBg.Size = UDim2.new(0, 175, 0, 10)
gripSliderBg.Position = UDim2.new(0, 90, 0, 300)
gripSliderBg.BackgroundColor3 = Color3.fromRGB(52, 52, 64)
gripSliderBg.BorderSizePixel = 0
gripSliderBg.Parent = frame
Instance.new("UICorner", gripSliderBg).CornerRadius = UDim.new(1, 0)

local gripSliderFill = Instance.new("Frame")
gripSliderFill.Size = UDim2.new(0.25, 0, 1, 0)
gripSliderFill.BackgroundColor3 = Color3.fromRGB(80, 170, 255)
gripSliderFill.BorderSizePixel = 0
gripSliderFill.Parent = gripSliderBg
Instance.new("UICorner", gripSliderFill).CornerRadius = UDim.new(1, 0)

local gripSliderKnob = Instance.new("TextButton")
gripSliderKnob.Size = UDim2.new(0, 16, 0, 16)
gripSliderKnob.Position = UDim2.new(0.25, -8, 0.5, -8)
gripSliderKnob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
gripSliderKnob.Text = ""
gripSliderKnob.Parent = gripSliderBg
Instance.new("UICorner", gripSliderKnob).CornerRadius = UDim.new(1, 0)

-- 숫자 입력칸 (기본 슬라이더 최대치 2.00 초과 입력 허용)
local gripNumLabel = Instance.new("TextLabel")
gripNumLabel.Size = UDim2.new(0, 36, 0, 18)
gripNumLabel.Position = UDim2.new(0, 270, 0, 296)
gripNumLabel.Text = "• 수치:"
gripNumLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
gripNumLabel.Font = Enum.Font.Gotham
gripNumLabel.TextSize = 8
gripNumLabel.BackgroundTransparency = 1
gripNumLabel.TextXAlignment = Enum.TextXAlignment.Left
gripNumLabel.Parent = frame

frictionBox = Instance.new("TextBox")
frictionBox.Size = UDim2.new(0, 62, 0, 18)
frictionBox.Position = UDim2.new(0, 306, 0, 296)
frictionBox.Text = "0.50"
frictionBox.BackgroundColor3 = Color3.fromRGB(48, 48, 58)
frictionBox.TextColor3 = Color3.fromRGB(255, 255, 255)
frictionBox.Font = Enum.Font.GothamBold
frictionBox.TextSize = 9
frictionBox.ClearTextOnFocus = false
frictionBox.Parent = frame
Instance.new("UICorner", frictionBox).CornerRadius = UDim.new(0, 3)

-- 🔥 마찰력 버튼 밑: 번아웃 버튼 (마찰력 0 -> 타이어 접지력 0)
local burnoutToggle = Instance.new("TextButton")
burnoutToggle.Size = UDim2.new(0, 74, 0, 18)
burnoutToggle.Position = UDim2.new(0, 10, 0, 318)
burnoutToggle.Text = "🔥 번아웃: OFF"
burnoutToggle.TextColor3 = Color3.new(1, 1, 1)
burnoutToggle.BackgroundColor3 = Color3.fromRGB(170, 55, 55)
burnoutToggle.Font = Enum.Font.GothamBold
burnoutToggle.TextSize = 8
burnoutToggle.Parent = frame
Instance.new("UICorner", burnoutToggle).CornerRadius = UDim.new(0, 3)

-- 🎈 에어 서스펜션 (1 ~ 5단계 슬라이더 + 무제한 +/- 높이 숫자칸)
local airSuspLabel = Instance.new("TextLabel")
airSuspLabel.Size = UDim2.new(0, 74, 0, 18)
airSuspLabel.Position = UDim2.new(0, 90, 0, 318)
airSuspLabel.Text = "🎈 에어서스: 3단계"
airSuspLabel.TextColor3 = Color3.fromRGB(170, 220, 255)
airSuspLabel.Font = Enum.Font.GothamBold
airSuspLabel.TextSize = 8
airSuspLabel.BackgroundTransparency = 1
airSuspLabel.TextXAlignment = Enum.TextXAlignment.Left
airSuspLabel.Parent = frame

local airSliderBg = Instance.new("Frame")
airSliderBg.Size = UDim2.new(0, 134, 0, 10)
airSliderBg.Position = UDim2.new(0, 166, 0, 322)
airSliderBg.BackgroundColor3 = Color3.fromRGB(52, 52, 64)
airSliderBg.BorderSizePixel = 0
airSliderBg.Parent = frame
Instance.new("UICorner", airSliderBg).CornerRadius = UDim.new(1, 0)

local airSliderFill = Instance.new("Frame")
airSliderFill.Size = UDim2.new(0.5, 0, 1, 0)
airSliderFill.BackgroundColor3 = Color3.fromRGB(90, 200, 140)
airSliderFill.BorderSizePixel = 0
airSliderFill.Parent = airSliderBg
Instance.new("UICorner", airSliderFill).CornerRadius = UDim.new(1, 0)

local airSliderKnob = Instance.new("TextButton")
airSliderKnob.Size = UDim2.new(0, 16, 0, 16)
airSliderKnob.Position = UDim2.new(0.5, -8, 0.5, -8)
airSliderKnob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
airSliderKnob.Text = ""
airSliderKnob.Parent = airSliderBg
Instance.new("UICorner", airSliderKnob).CornerRadius = UDim.new(1, 0)

airOffsetBox = Instance.new("TextBox")
airOffsetBox.Size = UDim2.new(0, 62, 0, 18)
airOffsetBox.Position = UDim2.new(0, 306, 0, 318)
airOffsetBox.Text = "0"
airOffsetBox.BackgroundColor3 = Color3.fromRGB(48, 48, 58)
airOffsetBox.TextColor3 = Color3.fromRGB(255, 255, 255)
airOffsetBox.Font = Enum.Font.GothamBold
airOffsetBox.TextSize = 9
airOffsetBox.ClearTextOnFocus = false
airOffsetBox.Parent = frame
Instance.new("UICorner", airOffsetBox).CornerRadius = UDim.new(0, 3)

-- ⚙️ 서스펜션 강도 조절 (1~5 슬라이더 + 무제한 +/- 숫자칸)
local suspStrLabel = Instance.new("TextLabel")
suspStrLabel.Size = UDim2.new(0, 150, 0, 18)
suspStrLabel.Position = UDim2.new(0, 10, 0, 340)
suspStrLabel.Text = "⚙️ 서스펜션강도: 3단계 (1.00)"
suspStrLabel.TextColor3 = Color3.fromRGB(255, 200, 120)
suspStrLabel.Font = Enum.Font.GothamBold
suspStrLabel.TextSize = 8
suspStrLabel.BackgroundTransparency = 1
suspStrLabel.TextXAlignment = Enum.TextXAlignment.Left
suspStrLabel.Parent = frame

local suspStrSliderBg = Instance.new("Frame")
suspStrSliderBg.Size = UDim2.new(0, 134, 0, 10)
suspStrSliderBg.Position = UDim2.new(0, 166, 0, 344)
suspStrSliderBg.BackgroundColor3 = Color3.fromRGB(52, 52, 64)
suspStrSliderBg.BorderSizePixel = 0
suspStrSliderBg.Parent = frame
Instance.new("UICorner", suspStrSliderBg).CornerRadius = UDim.new(1, 0)

local suspStrSliderFill = Instance.new("Frame")
suspStrSliderFill.Size = UDim2.new(0.5, 0, 1, 0)
suspStrSliderFill.BackgroundColor3 = Color3.fromRGB(255, 160, 75)
suspStrSliderFill.BorderSizePixel = 0
suspStrSliderFill.Parent = suspStrSliderBg
Instance.new("UICorner", suspStrSliderFill).CornerRadius = UDim.new(1, 0)

local suspStrSliderKnob = Instance.new("TextButton")
suspStrSliderKnob.Size = UDim2.new(0, 16, 0, 16)
suspStrSliderKnob.Position = UDim2.new(0.5, -8, 0.5, -8)
suspStrSliderKnob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
suspStrSliderKnob.Text = ""
suspStrSliderKnob.Parent = suspStrSliderBg
Instance.new("UICorner", suspStrSliderKnob).CornerRadius = UDim.new(1, 0)

suspStrengthBox = Instance.new("TextBox")
suspStrengthBox.Size = UDim2.new(0, 62, 0, 18)
suspStrengthBox.Position = UDim2.new(0, 306, 0, 340)
suspStrengthBox.Text = "1.00"
suspStrengthBox.BackgroundColor3 = Color3.fromRGB(48, 48, 58)
suspStrengthBox.TextColor3 = Color3.fromRGB(255, 255, 255)
suspStrengthBox.Font = Enum.Font.GothamBold
suspStrengthBox.TextSize = 9
suspStrengthBox.ClearTextOnFocus = false
suspStrengthBox.Parent = frame
Instance.new("UICorner", suspStrengthBox).CornerRadius = UDim.new(0, 3)


-- 상단 타이틀 및 제어 버튼
local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -220, 0, 22)
title.Position = UDim2.new(0.03, 0, 0, 0)
title.BackgroundTransparency = 1
title.Text = "⚡ 올인원 멀티 툴 (V3 풀옵션)"
title.TextColor3 = Color3.new(1, 1, 1)
title.TextSize = 10
title.Font = Enum.Font.GothamBold
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = frame

local prevSpecBtn = Instance.new("TextButton")
prevSpecBtn.Size = UDim2.fromOffset(36, 18)
prevSpecBtn.Position = UDim2.new(1, -196, 0, 2)
prevSpecBtn.Text = "◀ 이전"
prevSpecBtn.TextColor3 = Color3.new(1, 1, 1)
prevSpecBtn.BackgroundColor3 = Color3.fromRGB(70, 90, 130)
prevSpecBtn.TextSize = 8
prevSpecBtn.Font = Enum.Font.GothamBold
prevSpecBtn.Parent = frame
Instance.new("UICorner", prevSpecBtn).CornerRadius = UDim.new(0, 4)

local nextSpecBtn = Instance.new("TextButton")
nextSpecBtn.Size = UDim2.fromOffset(36, 18)
nextSpecBtn.Position = UDim2.new(1, -158, 0, 2)
nextSpecBtn.Text = "다음 ▶"
nextSpecBtn.TextColor3 = Color3.new(1, 1, 1)
nextSpecBtn.BackgroundColor3 = Color3.fromRGB(70, 90, 130)
nextSpecBtn.TextSize = 8
nextSpecBtn.Font = Enum.Font.GothamBold
nextSpecBtn.Parent = frame
Instance.new("UICorner", nextSpecBtn).CornerRadius = UDim.new(0, 4)

local stopSpecBtn = Instance.new("TextButton")
stopSpecBtn.Size = UDim2.fromOffset(38, 18)
stopSpecBtn.Position = UDim2.new(1, -120, 0, 2)
stopSpecBtn.Text = "👁️ 해제"
stopSpecBtn.TextColor3 = Color3.new(1, 1, 1)
stopSpecBtn.BackgroundColor3 = Color3.fromRGB(150, 65, 65)
stopSpecBtn.TextSize = 8
stopSpecBtn.Font = Enum.Font.GothamBold
stopSpecBtn.Parent = frame
Instance.new("UICorner", stopSpecBtn).CornerRadius = UDim.new(0, 4)

local lockDragBtn = Instance.new("TextButton")
lockDragBtn.Size = UDim2.fromOffset(68, 18)
lockDragBtn.Position = UDim2.new(1, -80, 0, 2)
lockDragBtn.Text = dragLocked and "🔒 잠금:ON" or "🔓 잠금:OFF"
lockDragBtn.TextColor3 = Color3.new(1, 1, 1)
lockDragBtn.BackgroundColor3 = dragLocked and Color3.fromRGB(180, 70, 70) or Color3.fromRGB(60, 120, 80)
lockDragBtn.TextSize = 8
lockDragBtn.Font = Enum.Font.GothamBold
lockDragBtn.Parent = frame
Instance.new("UICorner", lockDragBtn).CornerRadius = UDim.new(0, 4)

local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.fromOffset(18, 18)
closeBtn.Position = UDim2.new(1, -21, 0, 2)
closeBtn.Text = "✕"
closeBtn.TextColor3 = Color3.new(1, 1, 1)
closeBtn.BackgroundColor3 = Color3.fromRGB(180, 50, 50)
closeBtn.TextSize = 9
closeBtn.Font = Enum.Font.GothamBold
closeBtn.Parent = frame
Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 4)

-- 🚗 자동차 타도 플레이어 중심으로 회전 ON/OFF 버튼
local playerCenterRotEnabled = false
local isSpectating = false
local playerCenterRotBtn = Instance.new("TextButton")
playerCenterRotBtn.Size = UDim2.fromOffset(72, 16)
playerCenterRotBtn.Position = UDim2.new(1, -82, 0, 22)
playerCenterRotBtn.Text = "🚗 차타고회전:OFF"
playerCenterRotBtn.TextColor3 = Color3.new(1, 1, 1)
playerCenterRotBtn.BackgroundColor3 = Color3.fromRGB(170, 55, 55)
playerCenterRotBtn.TextSize = 7
playerCenterRotBtn.Font = Enum.Font.GothamBold
playerCenterRotBtn.Parent = frame
Instance.new("UICorner", playerCenterRotBtn).CornerRadius = UDim.new(0, 3)

local function syncPlayerCenterSubject()
	if isSpectating then return end
	local cam = workspace.CurrentCamera
	local char = LocalPlayer.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not cam then return end

	if playerCenterRotEnabled and hum and hum.SeatPart and hrp then
		cam.CameraSubject = hrp
	elseif hum then
		cam.CameraSubject = hum
	end
end

local function updatePlayerCenterRotUI()
	playerCenterRotBtn.Text = playerCenterRotEnabled and "🚗 차타고회전:ON" or "🚗 차타고회전:OFF"
	playerCenterRotBtn.BackgroundColor3 = playerCenterRotEnabled and Color3.fromRGB(45, 160, 85) or Color3.fromRGB(170, 55, 55)
	syncPlayerCenterSubject()
end

playerCenterRotBtn.Activated:Connect(function()
	playerCenterRotEnabled = not playerCenterRotEnabled
	updatePlayerCenterRotUI()
end)

local autoScanEnabled = false
local carGripEnabled = false
local burnoutEnabled = false
local prevGripBeforeBurnout = nil
local prevFrictionBeforeBurnout = nil
local currentFriction = 0.5
local airSuspStage = 3
local airHeightOffset = 0
local suspStrengthStage = 3
local suspStrengthValue = 1.0
local savedSpringLengths = {} -- [SpringConstraint] = {MinLength, MaxLength}
local savedSpringProps = {} -- [SpringConstraint] = {Stiffness, Damping}
local savedAirPivotOffset = nil -- {Model = model, AppliedY = num}
local scannedParts = {}
local originalPhysicalProps = {} -- [BasePart] = PhysicalProperties 또는 false(nil이었음)

local function updateCarGripUI()
	carGripToggle.Text = carGripEnabled and "🧊 마찰력: ON" or "🧊 마찰력: OFF"
	carGripToggle.BackgroundColor3 = carGripEnabled and Color3.fromRGB(45, 160, 85) or Color3.fromRGB(170, 55, 55)
end

local function updateBurnoutUI()
	burnoutToggle.Text = burnoutEnabled and "🔥 번아웃: ON" or "🔥 번아웃: OFF"
	burnoutToggle.BackgroundColor3 = burnoutEnabled and Color3.fromRGB(230, 110, 35) or Color3.fromRGB(170, 55, 55)
end

local function restoreScannedPartsFriction()
	for part, savedProp in pairs(originalPhysicalProps) do
		if part and part.Parent then
			pcall(function()
				part.CustomPhysicalProperties = (savedProp ~= false) and savedProp or nil
			end)
		end
	end
	table.clear(originalPhysicalProps)
end

local function applyFrictionToScannedParts(frictionValue)
	local frictionWeight = (frictionValue > 0.5) and 100 or 50
	for _, part in ipairs(scannedParts) do
		if part and part.Parent and part:IsA("BasePart") and not part.Anchored then
			if originalPhysicalProps[part] == nil then
				originalPhysicalProps[part] = part.CustomPhysicalProperties or false
			end
			local baseProp = (originalPhysicalProps[part] ~= false) and originalPhysicalProps[part] or part.CustomPhysicalProperties
			local density = baseProp and baseProp.Density or 0.7
			local elasticity = baseProp and baseProp.Elasticity or 0.5
			local elasticityWeight = baseProp and baseProp.ElasticityWeight or 1

			pcall(function()
				part.CustomPhysicalProperties = PhysicalProperties.new(
					density,
					frictionValue,
					elasticity,
					frictionWeight,
					elasticityWeight
				)
			end)
		end
	end
end

local function syncSliderVisualFromFriction(val)
	local clampedAlpha = math.clamp(val / 2.0, 0, 1)
	gripSliderFill.Size = UDim2.new(clampedAlpha, 0, 1, 0)
	gripSliderKnob.Position = UDim2.new(clampedAlpha, -8, 0.5, -8)

	if val <= 0.05 then
		gripSliderFill.BackgroundColor3 = Color3.fromRGB(255, 120, 60)
	elseif val <= 0.15 then
		gripSliderFill.BackgroundColor3 = Color3.fromRGB(100, 210, 255)
	elseif val >= 1.2 then
		gripSliderFill.BackgroundColor3 = Color3.fromRGB(255, 120, 70)
	else
		gripSliderFill.BackgroundColor3 = Color3.fromRGB(80, 170, 255)
	end
end

local function setFrictionValue(val, fromSlider)
	if type(val) ~= "number" or val ~= val then return end
	val = math.max(0, val)
	if fromSlider then
		val = math.floor(val * 100) / 100
		frictionBox.Text = string.format("%.2f", val)
	end
	currentFriction = val
	syncSliderVisualFromFriction(val)
	if carGripEnabled then
		applyFrictionToScannedParts(currentFriction)
	end
end

-- 에어 서스펜션 1~5단계 + 숫자칸(+/- 무제한) + 서스펜션 강도 조절 적용
local stageMultipliers = {
	[1] = 0.65,
	[2] = 0.82,
	[3] = 1.00,
	[4] = 1.18,
	[5] = 1.35,
}

local strengthStageMap = {
	[1] = 0.35,
	[2] = 0.68,
	[3] = 1.00,
	[4] = 1.45,
	[5] = 2.00,
}

local function refreshSuspStrengthLabel()
	suspStrLabel.Text = string.format("⚙️ 서스펜션강도: %d단계 (%.2f)", suspStrengthStage, suspStrengthValue)
end

local function applySuspStrengthToVehicle(val)
	local char = LocalPlayer.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local seat = hum and hum.SeatPart
	if not seat then return end
	local model = seat:FindFirstAncestorOfClass("Model") or seat.Parent
	if not model then return end

	for _, desc in ipairs(model:GetDescendants()) do
		if desc:IsA("SpringConstraint") then
			if not savedSpringProps[desc] then
				savedSpringProps[desc] = {
					Stiffness = desc.Stiffness,
					Damping = desc.Damping,
				}
			end
			local origProp = savedSpringProps[desc]
			pcall(function()
				desc.Stiffness = math.max(0, origProp.Stiffness * val)
				desc.Damping = math.max(0, origProp.Damping * math.sqrt(math.abs(val)))
			end)
		end
	end
end

local function setSuspStrengthStage(stage, syncText)
	stage = math.clamp(math.floor(stage + 0.5), 1, 5)
	suspStrengthStage = stage
	local alpha = (stage - 1) / 4
	suspStrSliderFill.Size = UDim2.new(alpha, 0, 1, 0)
	suspStrSliderKnob.Position = UDim2.new(alpha, -8, 0.5, -8)
	suspStrengthValue = strengthStageMap[stage] or 1.0
	if syncText then
		suspStrengthBox.Text = string.format("%.2f", suspStrengthValue)
	end
	refreshSuspStrengthLabel()
	applySuspStrengthToVehicle(suspStrengthValue)
end

local function applyAirSuspensionCombined()
	local char = LocalPlayer.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local seat = hum and hum.SeatPart
	if not seat then return end
	local model = seat:FindFirstAncestorOfClass("Model") or seat.Parent
	if not model then return end

	local mult = (stageMultipliers[airSuspStage] or 1) + (airHeightOffset * 0.05)
	mult = math.max(0.05, mult)

	local hasSpring = false
	for _, desc in ipairs(model:GetDescendants()) do
		if desc:IsA("SpringConstraint") then
			hasSpring = true
			if not savedSpringLengths[desc] then
				savedSpringLengths[desc] = {
					MinLength = desc.MinLength,
					MaxLength = desc.MaxLength,
				}
			end
			local orig = savedSpringLengths[desc]
			pcall(function()
				desc.MinLength = math.max(0.05, orig.MinLength * mult)
				desc.MaxLength = math.max(0.05, orig.MaxLength * mult)
			end)
		end
	end

	-- 스프링 제약이 없는 차량도 입력한 숫자만큼(+/-) 직접 높이 이동
	if not hasSpring and airHeightOffset ~= 0 then
		pcall(function()
			local root = model.PrimaryPart or seat
			if root and root:IsA("BasePart") then
				if not savedAirPivotOffset or savedAirPivotOffset.Model ~= model then
					savedAirPivotOffset = {
						Model = model,
						AppliedY = 0,
					}
				end
				local deltaY = airHeightOffset - savedAirPivotOffset.AppliedY
				if deltaY ~= 0 then
					model:PivotTo(model:GetPivot() * CFrame.new(0, deltaY, 0))
					savedAirPivotOffset.AppliedY = airHeightOffset
				end
			end
		end)
	elseif not hasSpring and airHeightOffset == 0 and savedAirPivotOffset and savedAirPivotOffset.Model == model then
		pcall(function()
			local deltaY = -savedAirPivotOffset.AppliedY
			if deltaY ~= 0 then
				model:PivotTo(model:GetPivot() * CFrame.new(0, deltaY, 0))
			end
			savedAirPivotOffset = nil
		end)
	end

	applySuspStrengthToVehicle(suspStrengthValue)
end

local function applyAirSuspensionStage(stage)
	stage = math.clamp(math.floor(stage + 0.5), 1, 5)
	airSuspStage = stage
	local alpha = (stage - 1) / 4
	airSliderFill.Size = UDim2.new(alpha, 0, 1, 0)
	airSliderKnob.Position = UDim2.new(alpha, -8, 0.5, -8)
	airSuspLabel.Text = "🎈 에어서스: " .. stage .. "단계"
	applyAirSuspensionCombined()
end

-- ================= 설정 저장 / 불러오기 함수 =================
local function saveConfig()
	if not writefile then return end
	pcall(function()
		local fPos = frame.Position
		local mPos = miniToggleBtn.Position
		local data = {
			FramePos = {XScale = fPos.X.Scale, XOffset = fPos.X.Offset, YScale = fPos.Y.Scale, YOffset = fPos.Y.Offset},
			MiniPos = {XScale = mPos.X.Scale, XOffset = mPos.X.Offset, YScale = mPos.Y.Scale, YOffset = mPos.Y.Offset},
			DragLocked = dragLocked,
			SpeedText = speedBox.Text,
			DistText = distInput.Text,
			OrbitText = orbitInput.Text,
			PartRotText = partRotInput.Text,
			ScanRangeText = scanRangeInput.Text,
			AutoScanIntervalText = autoScanIntervalInput.Text,
			PullForceText = pullForceInput.Text,
			AutoScanEnabled = autoScanEnabled,
			BlackHoleHeightText = blackHoleHeightInput.Text,
			TargetSummonHeightText = targetSummonHeightInput.Text,
			SmashSpeedText = smashSpeedInput.Text,
			SmashPowerText = smashPowerInput.Text,
			FbSpeedText = fbSpeedInput.Text,
			FbDistText = fbDistInput.Text,
			CarGripEnabled = carGripEnabled,
			FrictionText = frictionBox.Text,
			AirSuspStage = airSuspStage,
			AirOffsetText = airOffsetBox.Text,
			SuspStrengthStage = suspStrengthStage,
			SuspStrengthText = suspStrengthBox.Text,
		}
		writefile(configFileName, HttpService:JSONEncode(data))
	end)
end

local function updateDragLockUI()
	lockDragBtn.Text = dragLocked and "🔒 잠금:ON" or "🔓 잠금:OFF"
	lockDragBtn.BackgroundColor3 = dragLocked and Color3.fromRGB(180, 70, 70) or Color3.fromRGB(60, 120, 80)
end

local function updateAutoScanUI()
	autoScanToggle.Text = autoScanEnabled and "🔄 자동스캔: ON" or "🔄 자동스캔: OFF"
	autoScanToggle.BackgroundColor3 = autoScanEnabled and Color3.fromRGB(45, 160, 85) or Color3.fromRGB(170, 55, 55)
end

local function loadConfig()
	if not (writefile and readfile) then return end
	local success, content = pcall(readfile, configFileName)
	if not (success and content) then return end
	local decodeSuccess, data = pcall(HttpService.JSONDecode, HttpService, content)
	if not (decodeSuccess and data) then return end

	if data.FramePos then
		frame.Position = UDim2.new(data.FramePos.XScale, data.FramePos.XOffset, data.FramePos.YScale, data.FramePos.YOffset)
	end
	if data.MiniPos then
		miniToggleBtn.Position = UDim2.new(data.MiniPos.XScale, data.MiniPos.XOffset, data.MiniPos.YScale, data.MiniPos.YOffset)
	end
	if data.DragLocked ~= nil then
		dragLocked = data.DragLocked
		updateDragLockUI()
	end
	if data.SpeedText then speedBox.Text = data.SpeedText end
	if data.DistText then distInput.Text = data.DistText end
	if data.OrbitText then orbitInput.Text = data.OrbitText end
	if data.PartRotText then partRotInput.Text = data.PartRotText end
	if data.ScanRangeText then scanRangeInput.Text = data.ScanRangeText end
	if data.AutoScanIntervalText then autoScanIntervalInput.Text = data.AutoScanIntervalText end
	if data.PullForceText then pullForceInput.Text = data.PullForceText end
	if data.AutoScanEnabled ~= nil then
		autoScanEnabled = data.AutoScanEnabled
		updateAutoScanUI()
	end
	if data.BlackHoleHeightText then blackHoleHeightInput.Text = data.BlackHoleHeightText end
	if data.TargetSummonHeightText then targetSummonHeightInput.Text = data.TargetSummonHeightText end
	if data.SmashSpeedText then smashSpeedInput.Text = data.SmashSpeedText end
	if data.SmashPowerText then smashPowerInput.Text = data.SmashPowerText end
	if data.FbSpeedText then fbSpeedInput.Text = data.FbSpeedText end
	if data.FbDistText then fbDistInput.Text = data.FbDistText end
	if data.FrictionText then
		frictionBox.Text = data.FrictionText
		local parsed = tonumber(data.FrictionText)
		if parsed then
			setFrictionValue(parsed, false)
		end
	end
	if data.CarGripEnabled ~= nil then
		carGripEnabled = data.CarGripEnabled
		updateCarGripUI()
	end
	if data.AirOffsetText then
		airOffsetBox.Text = data.AirOffsetText
		local parsedOff = tonumber(data.AirOffsetText)
		if parsedOff then
			airHeightOffset = parsedOff
		end
	end
	if data.AirSuspStage then
		applyAirSuspensionStage(data.AirSuspStage)
	end
	if data.SuspStrengthStage then
		setSuspStrengthStage(data.SuspStrengthStage, false)
	end
	if data.SuspStrengthText then
		suspStrengthBox.Text = data.SuspStrengthText
		local parsedStr = tonumber(data.SuspStrengthText)
		if parsedStr then
			suspStrengthValue = parsedStr
			refreshSuspStrengthLabel()
			applySuspStrengthToVehicle(suspStrengthValue)
		end
	end
end

loadConfig()

-- 슬라이더 드래그 연결 (0.00 ~ 2.00)
local draggingGripSlider = false

local function onGripSliderInput(input)
	local relX = input.Position.X - gripSliderBg.AbsolutePosition.X
	local alpha = math.clamp(relX / math.max(gripSliderBg.AbsoluteSize.X, 1), 0, 1)
	setFrictionValue(alpha * 2.0, true)
end

gripSliderBg.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		draggingGripSlider = true
		onGripSliderInput(input)
	end
end)

gripSliderKnob.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		draggingGripSlider = true
	end
end)

UserInputService.InputChanged:Connect(function(input)
	if draggingGripSlider and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
		onGripSliderInput(input)
	end
end)

UserInputService.InputEnded:Connect(function(input)
	if draggingGripSlider and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
		draggingGripSlider = false
		saveConfig()
	end
end)

-- 에어 서스펜션 1~5단계 슬라이더 드래그 연결
local draggingAirSlider = false

local function onAirSliderInput(input)
	local relX = input.Position.X - airSliderBg.AbsolutePosition.X
	local alpha = math.clamp(relX / math.max(airSliderBg.AbsoluteSize.X, 1), 0, 1)
	local stage = math.clamp(math.floor(alpha * 4 + 1.5), 1, 5)
	applyAirSuspensionStage(stage)
end

airSliderBg.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		draggingAirSlider = true
		onAirSliderInput(input)
	end
end)

airSliderKnob.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		draggingAirSlider = true
	end
end)

UserInputService.InputChanged:Connect(function(input)
	if draggingAirSlider and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
		onAirSliderInput(input)
	end
end)

UserInputService.InputEnded:Connect(function(input)
	if draggingAirSlider and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
		draggingAirSlider = false
		saveConfig()
	end
end)

-- 서스펜션 강도 1~5단계 슬라이더 드래그 연결
local draggingSuspStr = false

local function onSuspStrInput(input)
	local relX = input.Position.X - suspStrSliderBg.AbsolutePosition.X
	local alpha = math.clamp(relX / math.max(suspStrSliderBg.AbsoluteSize.X, 1), 0, 1)
	setSuspStrengthStage(alpha * 4 + 1, true)
end

suspStrSliderBg.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		draggingSuspStr = true
		onSuspStrInput(input)
	end
end)

suspStrSliderKnob.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		draggingSuspStr = true
	end
end)

UserInputService.InputChanged:Connect(function(input)
	if draggingSuspStr and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
		onSuspStrInput(input)
	end
end)

UserInputService.InputEnded:Connect(function(input)
	if draggingSuspStr and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
		draggingSuspStr = false
		saveConfig()
	end
end)

-- 서스펜션 강도 숫자칸 (제한 없음, 음수(-) 허용)
suspStrengthBox.FocusLost:Connect(function()
	local parsed = tonumber(suspStrengthBox.Text)
	if parsed then
		suspStrengthValue = parsed
		refreshSuspStrengthLabel()
		applySuspStrengthToVehicle(suspStrengthValue)
	else
		suspStrengthBox.Text = tostring(suspStrengthValue)
	end
	saveConfig()
end)

-- 에어 서스펜션 높이 숫자칸 (최대 제한 없음, 음수(-) 허용)
airOffsetBox.FocusLost:Connect(function()
	local parsed = tonumber(airOffsetBox.Text)
	if parsed then
		airHeightOffset = parsed
		applyAirSuspensionCombined()
	else
		airOffsetBox.Text = tostring(airHeightOffset)
	end
	saveConfig()
end)

-- 숫자칸 입력 시 2.00 초과 값도 허용하여 그대로 적용
frictionBox.FocusLost:Connect(function()
	local parsed = tonumber(frictionBox.Text)
	if parsed and parsed >= 0 then
		setFrictionValue(parsed, false)
	else
		frictionBox.Text = tostring(currentFriction)
	end
	saveConfig()
end)

carGripToggle.Activated:Connect(function()
	carGripEnabled = not carGripEnabled
	updateCarGripUI()
	if carGripEnabled then
		local parsed = tonumber(frictionBox.Text)
		if parsed and parsed >= 0 then
			currentFriction = parsed
		end
		applyFrictionToScannedParts(currentFriction)
	else
		restoreScannedPartsFriction()
	end
	saveConfig()
end)

-- 🔥 번아웃 토글: 누르면 마찰력이 0으로 바뀌어 타이어 접지력 0에 가깝게 헛돌게 함
burnoutToggle.Activated:Connect(function()
	burnoutEnabled = not burnoutEnabled
	updateBurnoutUI()
	if burnoutEnabled then
		prevGripBeforeBurnout = carGripEnabled
		prevFrictionBeforeBurnout = frictionBox.Text
		carGripEnabled = true
		updateCarGripUI()
		frictionBox.Text = "0.00"
		setFrictionValue(0, false)
	else
		if prevFrictionBeforeBurnout ~= nil then
			frictionBox.Text = prevFrictionBeforeBurnout
			local parsed = tonumber(prevFrictionBeforeBurnout) or 0.5
			setFrictionValue(parsed, false)
		end
		if prevGripBeforeBurnout ~= nil then
			carGripEnabled = prevGripBeforeBurnout
			updateCarGripUI()
		end
		if carGripEnabled then
			applyFrictionToScannedParts(currentFriction)
		else
			restoreScannedPartsFriction()
		end
		prevGripBeforeBurnout = nil
		prevFrictionBeforeBurnout = nil
	end
end)

local allInputBoxes = {
	speedBox, distInput, orbitInput, partRotInput, scanRangeInput,
	autoScanIntervalInput, pullForceInput, blackHoleHeightInput, targetSummonHeightInput,
	smashSpeedInput, smashPowerInput, fbSpeedInput, fbDistInput
}

for _, box in ipairs(allInputBoxes) do
	box.FocusLost:Connect(saveConfig)
end

lockDragBtn.Activated:Connect(function()
	dragLocked = not dragLocked
	updateDragLockUI()
	saveConfig()
end)

miniToggleBtn.Activated:Connect(function()
	frame.Visible = not frame.Visible
end)


-- ================= BLACK HOLE V3 : VISUAL ENGINE =================
local CFG = {
    CoreRadius = 3.5,
    DiskSegments = 36,
    LensSegments = 28,
    StreamCount = 20,
    DustCount = 35,
    RotationSpeed = 0.75,
    InfallSpeed = 1.1,
    DiskTilt = 13,
    LightBrightness = 4,
    LightRange = 35,
    ShockwaveSpeed = 5,
}

local Active = false
local Clock = 0
local Folder
local RenderConnection
local RootAnchor
local Objects = {}
local RingSystems = {}
local Streams = {}
local Dust = {}
local Shockwaves = {}
local RandomGenerator = Random.new()

local WHITE = Color3.fromRGB(255, 245, 225)
local GOLD = Color3.fromRGB(255, 190, 105)
local ORANGE = Color3.fromRGB(255, 105, 40)
local RED = Color3.fromRGB(180, 35, 25)
local BLUE = Color3.fromRGB(100, 160, 255)
local DISK_TILT_CF = CFrame.Angles(math.rad(CFG.DiskTilt), 0, 0)

local function Register(object)
    table.insert(Objects, object)
    return object
end

local function NewPart(name, shape, size, color, material, transparency)
    local part = Instance.new("Part")
    part.Name = name
    part.Shape = shape
    part.Size = size
    part.Anchored = true
    part.CanCollide = false
    part.CanTouch = false
    part.CanQuery = false
    part.CastShadow = false
    part.Material = material
    part.Color = color
    part.Transparency = transparency or 0
    part.Parent = Folder
    return Register(part)
end

local function NewAnchor(name, position, rotation)
    local anchor = Instance.new("Part")
    anchor.Name = name
    anchor.Size = Vector3.new(0.1, 0.1, 0.1)
    anchor.Transparency = 1
    anchor.Anchored = true
    anchor.CanCollide = false
    anchor.CanTouch = false
    anchor.CanQuery = false
    anchor.CFrame = CFrame.new(position) * rotation
    anchor.Parent = Folder
    return Register(anchor)
end

local function CreateRing(name, radius, segments, width, colors, rotation, speed)
    local anchor = NewAnchor(name .. "_ANCHOR", RootAnchor.Position, rotation)
    local attachments = {}
    local twoPi = math.pi * 2
    for i = 1, segments do
        local angle = (i / segments) * twoPi
        local attachment = Instance.new("Attachment")
        attachment.Name = "RingPoint"
        attachment.Position = Vector3.new(math.cos(angle) * radius, 0, math.sin(angle) * radius)
        attachment.Parent = anchor
        attachments[i] = attachment
    end
    for i = 1, segments do
        local nextIndex = i % segments + 1
        local beam = Instance.new("Beam")
        beam.Name = name .. "_Segment"
        beam.Attachment0 = attachments[i]
        beam.Attachment1 = attachments[nextIndex]
        beam.Width0 = width
        beam.Width1 = width
        beam.Segments = 3
        beam.FaceCamera = false
        beam.LightEmission = 1
        beam.Color = ColorSequence.new(colors[i % #colors + 1], colors[(i + 1) % #colors + 1])
        beam.Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.08),
            NumberSequenceKeypoint.new(0.5, 0.22),
            NumberSequenceKeypoint.new(1, 0.08),
        })
        beam.Parent = anchor
        Register(beam)
    end
    table.insert(RingSystems, { Anchor = anchor, Rotation = rotation, Speed = speed })
end

local function CreateCore()
    local core = NewPart("EVENT_HORIZON", Enum.PartType.Ball, Vector3.new(CFG.CoreRadius * 2, CFG.CoreRadius * 2, CFG.CoreRadius * 2), Color3.new(0, 0, 0), Enum.Material.SmoothPlastic)
    core.Position = RootAnchor.Position

    local shell = NewPart("PHOTON_SHELL", Enum.PartType.Ball, Vector3.new(7.35, 7.35, 7.35), Color3.fromRGB(255, 135, 65), Enum.Material.Neon, 0.91)
    shell.Position = RootAnchor.Position

    local light = Instance.new("PointLight")
    light.Color = GOLD
    light.Brightness = CFG.LightBrightness
    light.Range = CFG.LightRange
    light.Shadows = false
    light.Parent = core
    Register(light)

    local light2 = Instance.new("PointLight")
    light2.Color = ORANGE
    light2.Brightness = 2
    light2.Range = 20
    light2.Shadows = false
    light2.Parent = core
    Register(light2)
end

local function CreateExtraLight()
    local dummyPart = NewPart("LIGHT_SOURCE", Enum.PartType.Ball, Vector3.new(1, 1, 1), Color3.new(0,0,0), Enum.Material.SmoothPlastic, 1)
    dummyPart.Position = RootAnchor.Position

    local light = Instance.new("PointLight")
    light.Color = GOLD
    light.Brightness = CFG.LightBrightness * 0.8
    light.Range = CFG.LightRange * 0.8
    light.Shadows = false
    light.Parent = dummyPart
    Register(light)
end

local function CreateAccretionDisk()
    local colors = { WHITE, GOLD, ORANGE, RED }
    local radii = { 4.2, 5.5, 7.0 }
    for i, radius in ipairs(radii) do
        local rotation = CFrame.Angles(math.rad(CFG.DiskTilt + i * 2), 0, math.rad(i * 2))
        CreateRing("ACCRETION_" .. i, radius, CFG.DiskSegments, 0.12 + (i * 0.025), colors, rotation, 1 / math.sqrt(radius))
    end
end

local function CreatePhotonRings()
    local rotation1 = CFrame.Angles(math.rad(80), 0, math.rad(15))
    local rotation2 = CFrame.Angles(math.rad(100), math.rad(20), 0)
    CreateRing("PHOTON_RING_A", 4.05, CFG.LensSegments, 0.20, {WHITE, WHITE, GOLD}, rotation1, -0.22)
    CreateRing("PHOTON_RING_B", 4.45, CFG.LensSegments, 0.10, {GOLD, ORANGE, WHITE}, rotation2, 0.32)
end

local function CreateStreams()
    for i = 1, CFG.StreamCount do
        local color = (i % 4 == 0) and WHITE or (i % 4 == 1) and GOLD or (i % 4 == 2) and ORANGE or BLUE
        local particle = NewPart("INFALLING_PLASMA", Enum.PartType.Ball, Vector3.new(0.19, 0.19, 0.19), color, Enum.Material.Neon)

        local a0 = Instance.new("Attachment", particle)
        a0.Position = Vector3.new(0, 0, 0.15)
        local a1 = Instance.new("Attachment", particle)
        a1.Position = Vector3.new(0, 0, -0.65)

        local trail = Instance.new("Trail")
        trail.Attachment0 = a0
        trail.Attachment1 = a1
        trail.Lifetime = 0.35
        trail.MinLength = 0.05
        trail.LightEmission = 1
        trail.FaceCamera = true
        trail.Color = ColorSequence.new(color, Color3.new(0, 0, 0))
        trail.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.05), NumberSequenceKeypoint.new(1, 1) })
        trail.WidthScale = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(1, 0) })
        trail.Parent = particle

        Register(trail)
        table.insert(Streams, {
            Part = particle,
            Angle = RandomGenerator:NextNumber(0, math.pi * 2),
            Radius = RandomGenerator:NextNumber(9, 15),
            Height = RandomGenerator:NextNumber(-2, 2),
            Speed = RandomGenerator:NextNumber(0.8, 1.5),
        })
    end
end

local function CreateDust()
    for i = 1, CFG.DustCount do
        local size = RandomGenerator:NextNumber(0.035, 0.12)
        local particle = NewPart("COSMIC_DUST", Enum.PartType.Ball, Vector3.new(size, size, size), i % 3 == 0 and WHITE or GOLD, Enum.Material.Neon, 0.15)
        table.insert(Dust, {
            Part = particle,
            Angle = RandomGenerator:NextNumber(0, math.pi * 2),
            Radius = RandomGenerator:NextNumber(9, 19),
            Height = RandomGenerator:NextNumber(-5, 5),
            Speed = RandomGenerator:NextNumber(0.05, 0.35),
        })
    end
end

local function CreateParticleSystems()
    local emitterAnchor = NewAnchor("COSMIC_PARTICLE_SOURCE", RootAnchor.Position, DISK_TILT_CF)

    local emitter = Instance.new("ParticleEmitter")
    emitter.Name = "PLASMA_FIELD"
    emitter.Texture = "rbxasset://textures/particles/sparkles_main.dds"
    emitter.Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, WHITE), ColorSequenceKeypoint.new(0.4, GOLD), ColorSequenceKeypoint.new(1, ORANGE) })
    emitter.LightEmission = 1
    emitter.Rate = 32
    emitter.Lifetime = NumberRange.new(0.5, 1.8)
    emitter.Speed = NumberRange.new(1, 4)
    emitter.SpreadAngle = Vector2.new(180, 180)
    emitter.Rotation = NumberRange.new(0, 360)
    emitter.RotSpeed = NumberRange.new(-180, 180)
    emitter.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.15), NumberSequenceKeypoint.new(0.5, 0.09), NumberSequenceKeypoint.new(1, 0) })
    emitter.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.1), NumberSequenceKeypoint.new(0.8, 0.3), NumberSequenceKeypoint.new(1, 1) })
    emitter.Parent = emitterAnchor
    Register(emitter)

    local hot = Instance.new("ParticleEmitter")
    hot.Name = "HOT_PLASMA"
    hot.Texture = "rbxasset://textures/particles/sparkles_main.dds"
    hot.Color = ColorSequence.new(WHITE, ORANGE)
    hot.LightEmission = 1
    hot.Rate = 14
    hot.Lifetime = NumberRange.new(0.4, 1.1)
    hot.Speed = NumberRange.new(2, 5)
    hot.SpreadAngle = Vector2.new(180, 180)
    hot.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.11), NumberSequenceKeypoint.new(1, 0) })
    hot.Parent = emitterAnchor
    Register(hot)
end

local function CreateJets()
    local function MakeJet(direction, color, height)
        local startAttachment = Instance.new("Attachment", RootAnchor)
        startAttachment.Position = direction * 1.0
        Register(startAttachment)

        local endAttachment = Instance.new("Attachment", RootAnchor)
        endAttachment.Position = direction * height
        Register(endAttachment)

        local beam = Instance.new("Beam")
        beam.Name = "ENERGY_JET"
        beam.Attachment0 = startAttachment
        beam.Attachment1 = endAttachment
        beam.Width0 = 1.2
        beam.Width1 = 0.12
        beam.CurveSize0 = 1.2
        beam.CurveSize1 = -1.2
        beam.Segments = 24
        beam.FaceCamera = true
        beam.LightEmission = 1
        beam.Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, WHITE), ColorSequenceKeypoint.new(0.4, color), ColorSequenceKeypoint.new(1, ORANGE) })
        beam.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.15), NumberSequenceKeypoint.new(1, 0.9) })
        beam.Parent = RootAnchor
        Register(beam)
    end

    MakeJet(Vector3.new(0, 1, 0), BLUE, 18)
    MakeJet(Vector3.new(0, -1, 0), GOLD, 15)
end

local function CreateShockwaves()
    local segCount = 32
    local dirs = {}
    for j = 1, segCount do
        local angle = (j - 1) / segCount * math.pi * 2
        dirs[j] = Vector3.new(math.cos(angle), 0, math.sin(angle))
    end

    for i = 1, 3 do
        local anchor = NewAnchor("SHOCKWAVE_" .. i, RootAnchor.Position, DISK_TILT_CF)
        local attachments = {}
        local initRadius = 8 + i * 3
        for j = 1, segCount do
            local att = Instance.new("Attachment", anchor)
            att.Position = dirs[j] * initRadius
            attachments[j] = att
        end

        for j = 1, segCount do
            local nextIndex = j % segCount + 1
            local beam = Instance.new("Beam")
            beam.Attachment0 = attachments[j]
            beam.Attachment1 = attachments[nextIndex]
            beam.Width0 = 0.09
            beam.Width1 = 0.09
            beam.FaceCamera = false
            beam.LightEmission = 1
            beam.Color = ColorSequence.new(i == 1 and WHITE or GOLD)
            beam.Transparency = NumberSequence.new(0.25)
            beam.Parent = anchor
            Register(beam)
        end

        table.insert(Shockwaves, {
            Anchor = anchor,
            Attachments = attachments,
            Dirs = dirs,
            Radius = initRadius,
            Speed = CFG.ShockwaveSpeed * (0.7 + i * 0.12),
        })
    end
end

local function GetDiskPosition(rootPos, rootRot, radius, angle, height)
    local localPos = Vector3.new(math.cos(angle) * radius, height or 0, math.sin(angle) * radius)
    return rootPos + rootRot:VectorToWorldSpace(localPos)
end

local function StopV3BlackHole()
    Active = false
    if RenderConnection then
        RenderConnection:Disconnect()
        RenderConnection = nil
    end
    if Folder then
        Folder:Destroy()
        Folder = nil
    end
    table.clear(Objects)
    table.clear(RingSystems)
    table.clear(Streams)
    table.clear(Dust)
    table.clear(Shockwaves)
    RootAnchor = nil
end

local function StartV3BlackHole(pos, includeCore)
	StopV3BlackHole()

	Folder = Instance.new("Folder")
	Folder.Name = "BLACK_HOLE_V3_LOCAL"
	Folder.Parent = workspace

	Clock = 0
	RootAnchor = NewAnchor("BLACK_HOLE_ROOT", pos, DISK_TILT_CF)

	if includeCore then
		CreateCore()
	else
		CreateExtraLight()
	end

	CreateAccretionDisk()
	CreatePhotonRings()
	CreateStreams()
	CreateDust()
	CreateParticleSystems()
	CreateJets()
	CreateShockwaves()

	Active = true
	RenderConnection = RunService.RenderStepped:Connect(function(dt)
		if not Active or not Folder or not Folder.Parent then
			StopV3BlackHole()
			return
		end

		local currentCenter = pos
		if not isPositionLocked then
			local char = LocalPlayer.Character
			local hrp = char and char:FindFirstChild("HumanoidRootPart")
			if hrp then
				local bhY = tonumber(blackHoleHeightInput.Text) or 4
				currentCenter = hrp.Position + Vector3.new(0, bhY, 0)
				pos = currentCenter
				RootAnchor.CFrame = CFrame.new(currentCenter) * DISK_TILT_CF
			end
		end

		local clampedDt = math.min(dt, 0.05)
		Clock += clampedDt
		local spin = Clock * CFG.RotationSpeed
		local rootRot = RootAnchor.CFrame.Rotation

		for _, system in ipairs(RingSystems) do
			system.Anchor.CFrame = CFrame.new(currentCenter) * system.Rotation * CFrame.Angles(0, spin * system.Speed, 0)
		end

		for _, stream in ipairs(Streams) do
			stream.Radius -= clampedDt * CFG.InfallSpeed * stream.Speed
			if stream.Radius < 3.8 then
				stream.Radius = RandomGenerator:NextNumber(10, 16)
				stream.Angle = RandomGenerator:NextNumber(0, math.pi * 2)
				stream.Height = RandomGenerator:NextNumber(-2, 2)
			end
			local radius = stream.Radius
			local bend = 2.8 / math.max(radius, 1)
			local angle = stream.Angle + spin * 0.15 + bend
			local height = stream.Height * math.clamp(radius / 8, 0.15, 1)
			stream.Part.Position = GetDiskPosition(currentCenter, rootRot, radius, angle, height)
		end

		for _, dust in ipairs(Dust) do
			dust.Angle += clampedDt * dust.Speed
			dust.Part.Position = GetDiskPosition(currentCenter, rootRot, dust.Radius, dust.Angle, dust.Height)
		end

		local waveBaseCF = CFrame.new(currentCenter) * DISK_TILT_CF * CFrame.Angles(0, spin * 0.15, 0)
		for _, wave in ipairs(Shockwaves) do
			wave.Radius += clampedDt * wave.Speed
			if wave.Radius > 19 then wave.Radius = 7 end
			local r = wave.Radius
			local atts = wave.Attachments
			local dirs = wave.Dirs
			for i = 1, #atts do
				atts[i].Position = dirs[i] * r
			end
			wave.Anchor.CFrame = waveBaseCF
		end
	end)

	return true
end


-- ================= 연동 로직 =================
local speedEnabled = false
local humanoid
local originalSpeed = 16

local isBlackHoleActive = false
isPositionLocked = false
local lockedCenterPos = nil

local selectedTarget = nil
local isHoverActive = false
local isFrontBackActive = false
local isSmashActive = false
local isTargetBlackHoleActive = false
local smashTimer = 0
local fbTimer = 0

local characterAddedConnection = nil

local function getHumanoid(player)
	local char = player and player.Character
	return char and char:FindFirstChildOfClass("Humanoid")
end

speedToggle.Activated:Connect(function()
	speedEnabled = not speedEnabled
	if speedEnabled then
		humanoid = getHumanoid(LocalPlayer)
		if humanoid then originalSpeed = humanoid.WalkSpeed end
		speedToggle.Text = "스피드: ON"
		speedToggle.BackgroundColor3 = Color3.fromRGB(45, 160, 85)
	else
		if humanoid and humanoid.Parent then
			humanoid.WalkSpeed = originalSpeed
		end
		speedToggle.Text = "스피드: OFF"
		speedToggle.BackgroundColor3 = Color3.fromRGB(170, 55, 55)
	end
end)

local function getVehicle()
	local char = LocalPlayer.Character
	if not char then return nil end
	local hum = char:FindFirstChildOfClass("Humanoid")
	if hum and hum.SeatPart then
		return hum.SeatPart.Parent
	end
	return nil
end

local function getFilterInstances()
	local excludeList = {}
	for _, player in ipairs(Players:GetPlayers()) do
		if player.Character then
			table.insert(excludeList, player.Character)
		end
	end
	local vehicle = getVehicle()
	if vehicle then
		table.insert(excludeList, vehicle)
	end
	return excludeList
end

local overlapParams = OverlapParams.new()
overlapParams.FilterType = Enum.RaycastFilterType.Exclude

local function scanNearbyParts()
	local character = LocalPlayer.Character
	local hrp = character and character:FindFirstChild("HumanoidRootPart")
	if not hrp then return end

	if carGripEnabled then
		restoreScannedPartsFriction()
	end

	local scanRadius = tonumber(scanRangeInput.Text) or 10
	local tempParts = {}
	overlapParams.FilterDescendantsInstances = getFilterInstances()
	local parts = workspace:GetPartBoundsInRadius(hrp.Position, scanRadius, overlapParams)

	for _, part in ipairs(parts) do
		if part:IsA("BasePart") and not part.Anchored and part.AssemblyMass < 5000 then
			table.insert(tempParts, part)
		end
	end
	scannedParts = tempParts

	if carGripEnabled then
		applyFrictionToScannedParts(currentFriction)
	end
end

scanBtn.Activated:Connect(scanNearbyParts)

autoScanToggle.Activated:Connect(function()
	autoScanEnabled = not autoScanEnabled
	updateAutoScanUI()
	if autoScanEnabled then
		scanNearbyParts()
	end
	saveConfig()
end)

task.spawn(function()
	while screenGui.Parent do
		local interval = tonumber(autoScanIntervalInput.Text)
		if not interval or interval < 0.02 then
			interval = 0.1
		end
		if autoScanEnabled then
			scanNearbyParts()
		end
		task.wait(interval)
	end
end)

-- 📌 위치 고정 버튼 (고정 상태 토글)
lockPosBtn.Activated:Connect(function()
	local character = LocalPlayer.Character
	local hrp = character and character:FindFirstChild("HumanoidRootPart")
	if not hrp then return end

	isPositionLocked = not isPositionLocked
	if isPositionLocked then
		local bhY = tonumber(blackHoleHeightInput.Text) or 4
		lockedCenterPos = hrp.Position + Vector3.new(0, bhY, 0)
		lockPosBtn.Text = "📌 고정ON"
		lockPosBtn.BackgroundColor3 = Color3.fromRGB(50, 150, 220)
	else
		lockedCenterPos = nil
		lockPosBtn.Text = "📌 고정OFF"
		lockPosBtn.BackgroundColor3 = Color3.fromRGB(120, 120, 130)
		if isBlackHoleActive then
			isBlackHoleActive = false
			blackHoleToggle.Text = "🕳️ 블랙홀 가동 (OFF)"
			blackHoleToggle.BackgroundColor3 = Color3.fromRGB(180, 70, 70)
			StopV3BlackHole()
		end
	end
	saveConfig()
end)

-- 🕳️ 블랙홀 가동 버튼
blackHoleToggle.Activated:Connect(function()
	if isBlackHoleActive then
		isBlackHoleActive = false
		blackHoleToggle.Text = "🕳️ 블랙홀 가동 (OFF)"
		blackHoleToggle.BackgroundColor3 = Color3.fromRGB(180, 70, 70)
		StopV3BlackHole()
		return
	end

	local char = LocalPlayer.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	if not hrp then return end

	local bhY = tonumber(blackHoleHeightInput.Text) or 4
	local started = false
	if isPositionLocked and lockedCenterPos then
		started = StartV3BlackHole(lockedCenterPos, true)
	else
		started = StartV3BlackHole(hrp.Position + Vector3.new(0, bhY, 0), false)
	end

	if started then
		isBlackHoleActive = true
		blackHoleToggle.Text = "🕳️ 블랙홀 가동 (ON)"
		blackHoleToggle.BackgroundColor3 = Color3.fromRGB(50, 205, 50)
	end
end)

targetBlackHoleBtn.Activated:Connect(function()
	if not selectedTarget then return end
	isTargetBlackHoleActive = not isTargetBlackHoleActive
	if isTargetBlackHoleActive then
		targetBlackHoleBtn.Text = "🌀 타겟 위치 블랙홀 (ON)"
		targetBlackHoleBtn.BackgroundColor3 = Color3.fromRGB(50, 180, 120)
	else
		targetBlackHoleBtn.Text = "🌀 타겟 플레이어 위치 블랙홀 소환 (OFF)"
		targetBlackHoleBtn.BackgroundColor3 = Color3.fromRGB(80, 120, 180)
	end
end)

local function updateSpectateCamera()
	if isSpectating and selectedTarget then
		local hum = getHumanoid(selectedTarget)
		if hum then
			workspace.CurrentCamera.CameraSubject = hum
		end
	end
end

local function stopSpectating()
	isSpectating = false
	if characterAddedConnection then
		characterAddedConnection:Disconnect()
		characterAddedConnection = nil
	end
	local hum = getHumanoid(LocalPlayer)
	if hum then
		workspace.CurrentCamera.CameraSubject = hum
	end
	syncPlayerCenterSubject()
	targetLabel.Text = "🎯 타겟/관전: 없음 (해제됨)"
end

stopSpecBtn.Activated:Connect(stopSpectating)

local function getValidPlayers()
	local list = {}
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= LocalPlayer then table.insert(list, plr) end
	end
	table.sort(list, function(a, b) return a.Name:lower() < b.Name:lower() end)
	return list
end

local function setTargetPlayer(plr)
	selectedTarget = plr
	isSpectating = true
	targetLabel.Text = "🎯 타겟&관전: " .. plr.DisplayName
	updateSpectateCamera()

	if characterAddedConnection then
		characterAddedConnection:Disconnect()
		characterAddedConnection = nil
	end

	characterAddedConnection = plr.CharacterAdded:Connect(function(newCharacter)
		if isSpectating and selectedTarget == plr then
			task.spawn(function()
				local hum = newCharacter:WaitForChild("Humanoid", 5)
				if hum and isSpectating and selectedTarget == plr then
					workspace.CurrentCamera.CameraSubject = hum
				end
			end)
		end
	end)
end

local function cycleTarget(step)
	local list = getValidPlayers()
	if #list == 0 then return end
	local currentIndex = step > 0 and 0 or 1
	for idx, plr in ipairs(list) do
		if plr == selectedTarget then currentIndex = idx break end
	end
	currentIndex = ((currentIndex - 1 + step) % #list) + 1
	setTargetPlayer(list[currentIndex])
end

prevSpecBtn.Activated:Connect(function()
	cycleTarget(-1)
end)

nextSpecBtn.Activated:Connect(function()
	cycleTarget(1)
end)

local function refreshPlayerList()
	for _, child in ipairs(playerScroll:GetChildren()) do
		if child:IsA("TextButton") then child:Destroy() end
	end

	for _, plr in ipairs(getValidPlayers()) do
		local btn = Instance.new("TextButton")
		btn.Size = UDim2.new(1, -6, 0, 16)
		btn.BackgroundColor3 = (selectedTarget == plr) and Color3.fromRGB(60, 140, 200) or Color3.fromRGB(52, 52, 62)
		btn.Text = " " .. plr.DisplayName .. " (@" .. plr.Name .. ")"
		btn.TextColor3 = Color3.new(1, 1, 1)
		btn.Font = Enum.Font.Gotham
		btn.TextSize = 8
		btn.TextXAlignment = Enum.TextXAlignment.Left
		btn.Parent = playerScroll
		Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 3)

		btn.Activated:Connect(function()
			setTargetPlayer(plr)
			refreshPlayerList()
		end)
	end
end

refreshBtn.Activated:Connect(refreshPlayerList)
refreshPlayerList()

summonBtn.Activated:Connect(function()
	if #scannedParts == 0 or not selectedTarget then return end
	isHoverActive = not isHoverActive
	if isHoverActive then
		summonBtn.Text = "⬆️ 소환중(ON)"
		summonBtn.BackgroundColor3 = Color3.fromRGB(50, 180, 90)
	else
		summonBtn.Text = "⬆️ 머리위소환"
		summonBtn.BackgroundColor3 = Color3.fromRGB(140, 90, 180)
	end
end)

frontBackBtn.Activated:Connect(function()
	if #scannedParts == 0 or not selectedTarget then return end
	isFrontBackActive = not isFrontBackActive
	fbTimer = 0
	if isFrontBackActive then
		frontBackBtn.Text = "↔️ 왕복중(ON)"
		frontBackBtn.BackgroundColor3 = Color3.fromRGB(50, 160, 200)
	else
		frontBackBtn.Text = "↔️ 앞뒤왕복"
		frontBackBtn.BackgroundColor3 = Color3.fromRGB(60, 140, 180)
	end
end)

smashBtn.Activated:Connect(function()
	if #scannedParts == 0 or not selectedTarget then return end
	isSmashActive = not isSmashActive
	smashTimer = 0
	if isSmashActive then
		smashBtn.Text = "🔨 찍는중(ON)"
		smashBtn.BackgroundColor3 = Color3.fromRGB(220, 100, 30)
	else
		smashBtn.Text = "🔨 내리찍기"
		smashBtn.BackgroundColor3 = Color3.fromRGB(180, 60, 60)
	end
end)

local function bindDrag(targetGui, getMovedGui)
	local dragging, dragStart, startPos
	targetGui.InputBegan:Connect(function(input)
		if dragLocked then return end
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = input.Position
			startPos = getMovedGui().Position
		end
	end)

	UserInputService.InputChanged:Connect(function(input)
		if dragLocked or not dragging then return end
		if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
			local delta = input.Position - dragStart
			getMovedGui().Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
		end
	end)

	UserInputService.InputEnded:Connect(function(input)
		if drag		if dragging and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
			dragging = false
			saveConfig()
		end
	end)
end

bindDrag(title, function() return frame end)
bindDrag(miniToggleBtn, function() return miniToggleBtn end)

task.spawn(function()
	while screenGui.Parent do
		task.wait(10)
		if not screenGui.Parent then break end
		refreshPlayerList()
		if isSpectating then
			updateSpectateCamera()
		end
	end
end)

local heartbeatConn
closeBtn.Activated:Connect(function()
	autoScanEnabled = false
	carGripEnabled = false
	burnoutEnabled = false
	for spring, orig in pairs(savedSpringLengths) do
		if spring and spring.Parent then
			pcall(function()
				spring.MinLength = orig.MinLength
				spring.MaxLength = orig.MaxLength
			end)
		end
	end
	for spring, origProp in pairs(savedSpringProps) do
		if spring and spring.Parent then
			pcall(function()
				spring.Stiffness = origProp.Stiffness
				spring.Damping = origProp.Damping
			end)
		end
	end
	table.clear(savedSpringLengths)
	table.clear(savedSpringProps)
	restoreScannedPartsFriction()
	playerCenterRotEnabled = false
	syncPlayerCenterSubject()
	StopV3BlackHole()
	if characterAddedConnection then
		characterAddedConnection:Disconnect()
		characterAddedConnection = nil
	end
	if heartbeatConn then
		heartbeatConn:Disconnect()
		heartbeatConn = nil
	end
	screenGui:Destroy()
end)

-- 🚀 메인 물리 루프
local UP_AXIS = Vector3.new(0, 1, 0)
local FALLBACK_TANGENT = Vector3.new(0, 0, 1)
local FALLBACK_DIR = Vector3.new(1, 0, 0)

heartbeatConn = RunService.Heartbeat:Connect(function(dt)
	local character = LocalPlayer.Character
	local rootPart = character and character:FindFirstChild("HumanoidRootPart")
	if not rootPart then return end

	if playerCenterRotEnabled and not isSpectating then
		syncPlayerCenterSubject()
	end

	if speedEnabled then
		if not humanoid or not humanoid.Parent then
			humanoid = getHumanoid(LocalPlayer)
		end
		if humanoid then
			local value = tonumber(speedBox.Text)
			if value then humanoid.WalkSpeed = math.clamp(value, 0, 1000) end
		end
	end

	local centerPos = rootPart.Position
	local targetChar = selectedTarget and selectedTarget.Character
	local targetRoot = targetChar and targetChar:FindFirstChild("HumanoidRootPart")

	if isTargetBlackHoleActive and targetRoot then
		centerPos = targetRoot.Position
	elseif isPositionLocked and lockedCenterPos then
		centerPos = lockedCenterPos
	end

	local pullStrength = math.max(0, tonumber(pullForceInput.Text) or 22)

	if isBlackHoleActive then
		local targetDist = tonumber(distInput.Text) or 10
		local orbitSpeed = tonumber(orbitInput.Text) or 25
		local partRotSpeed = tonumber(partRotInput.Text) or 20
		local angVel = Vector3.new(partRotSpeed, partRotSpeed, partRotSpeed)
		local centerY = centerPos.Y

		for i = #scannedParts, 1, -1 do
			local part = scannedParts[i]
			if part and part.Parent and not part.Anchored then
				local pPos = part.Position
				local flatOffset = Vector3.new(pPos.X - centerPos.X, 0, pPos.Z - centerPos.Z)
				local flatDist = flatOffset.Magnitude

				local flatDir = flatDist > 0.1 and (flatOffset / flatDist) or FALLBACK_DIR
				local radialSpeed = (targetDist - flatDist) * pullStrength

				local tangent = UP_AXIS:Cross(flatDir)
				if tangent.Magnitude < 0.1 then
					tangent = FALLBACK_TANGENT
				else
					tangent = tangent.Unit
				end

				local ySpeed = (centerY - pPos.Y) * pullStrength

				part.AssemblyLinearVelocity = (flatDir * radialSpeed) + (tangent * orbitSpeed) + Vector3.new(0, ySpeed, 0)
				part.AssemblyAngularVelocity = angVel
			else
				table.remove(scannedParts, i)
			end
		end
	end

	if targetRoot then
		local targetPos = targetRoot.Position
		local tY = tonumber(targetSummonHeightInput.Text) or 30

		if isSmashActive then
			local smashFreq = tonumber(smashSpeedInput.Text) or 8
			local actualPower = tonumber(smashPowerInput.Text) or 150
			smashTimer += dt
			local wave = math.sin(smashTimer * smashFreq * math.pi)
			local currentOffsetY = (wave >= 0) and (wave * tY) or (wave * 6)
			local extraDownForce = (wave >= 0) and 0 or -actualPower
			local goalPos = targetPos + Vector3.new(0, currentOffsetY, 0)

			for _, part in ipairs(scannedParts) do
				if part and part.Parent and not part.Anchored then
					local diff = goalPos - part.Position
					part.AssemblyLinearVelocity = Vector3.new(diff.X * pullStrength, (diff.Y * pullStrength) + extraDownForce, diff.Z * pullStrength)
					part.AssemblyAngularVelocity = Vector3.zero
				end
			end
		elseif isFrontBackActive then
			local fbSpeed = tonumber(fbSpeedInput.Text) or 5
			local fbDist = tonumber(fbDistInput.Text) or 10
			fbTimer += dt
			local wave = math.sin(fbTimer * fbSpeed * math.pi)
			local goalPos = targetPos + Vector3.new(0, 5, 0) + (targetRoot.CFrame.LookVector * (wave * fbDist))

			for _, part in ipairs(scannedParts) do
				if part and part.Parent and not part.Anchored then
					local diff = goalPos - part.Position
					part.AssemblyLinearVelocity = diff * pullStrength
					part.AssemblyAngularVelocity = Vector3.zero
				end
			end
		elseif isHoverActive then
			local goalPos = targetPos + Vector3.new(0, tY, 0)

			for _, part in ipairs(scannedParts) do
				if part and part.Parent and not part.Anchored then
					local diff = goalPos - part.Position
					part.AssemblyLinearVelocity = diff * pullStrength
					part.AssemblyAngularVelocity = Vector3.zero
				end
			end
		end
	end
end)

print("⚡ 올인원 멀티 툴 (타겟 소환 높이 분리 + 리스폰 자동 관전 추적 + 자동 파트 탐지 + 스캔 파트 마찰력 + 번아웃 + 에어 서스펜션 + 높이 숫자오프셋 + 서스펜션 강도) 로드 완료!")
