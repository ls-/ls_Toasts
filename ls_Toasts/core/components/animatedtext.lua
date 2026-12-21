local _, addon = ...
local C, D, L = addon.C, addon.D, addon.L
addon.AnimatedText = {}

-- Lua
local _G = getfenv(0)
local m_ceil = _G.math.ceil
local m_floor = _G.math.floor
local m_lerp = _G.math.lerp
local m_saturate = _G.math.saturate
local next = _G.next

-- Mine
local cache = {}

local DURATION = 0.5

local animator = CreateFrame("Frame", "LSToastsTextAnimator")
local textsToAnimate = {}
local add, remove

local function animator_OnUpdate(_, elapsed)
	for text, data in next, textsToAnimate do
		data.elapsed = data.elapsed + elapsed

		local newValue
		if data.value >= data.targetValue then
			newValue = m_floor(m_lerp(data.value, data.targetValue, m_saturate(data.elapsed / DURATION)))
		else
			newValue = m_ceil(m_lerp(data.value, data.targetValue, m_saturate(data.elapsed / DURATION)))
		end

		data.value = newValue

		if data.formatter then
			text:SetText(data.formatter(newValue))
		else
			text:SetText(newValue)
		end

		if newValue == data.targetValue then
			remove(text)
		end
	end
end

function add(obj, data)
	textsToAnimate[obj] = data

	if not animator:GetScript("OnUpdate") then
		animator:SetScript("OnUpdate", animator_OnUpdate)
	end
end

function remove(obj)
	textsToAnimate[obj] = nil

	if not next(textsToAnimate) then
		animator:SetScript("OnUpdate", animator_OnUpdate)
	end
end

local text_proto = {}
do
	function text_proto:SetAnimatedText(value, formatter)
		local data = cache[self]

		if not self:IsVisible() or (data.value == value) then
			data.value = value
			data.targetValue = nil
			data.elapsed = 0
			data.formatter = formatter

			if formatter then
				self:SetText(formatter(value))
			else
				self:SetText(value)
			end

			remove(self)
		else
			data.value = data.value
			data.targetValue = value
			data.elapsed = 0
			data.formatter = formatter

			add(self, data)
		end
	end

	function text_proto:ResetText()
		cache[self].value = 1
		cache[self].targetValue = nil
		cache[self].formatter = nil

		remove(self)

		self:SetText("")
	end
end

function addon.AnimatedText:Create(parent, drawLayer)
	local text = Mixin(parent:CreateFontString(nil, drawLayer), text_proto)

	cache[text] = {
		value = 1,
	}

	return text
end
