local function StartReadBlock(self)
	if self.blockers >= 0 then
		self.isLocked.Value = true
		self.blockers = self.blockers + 1
	end

	return self.blockers >= 0
end

local function EndReadBlock(self)
	local hasBlockers = self.blockers > 0
	if hasBlockers then
		self.blockers = self.blockers - 1
		if self.blockers == 0 then
			self.isLocked.Value = false
		end
	end

	return hasBlockers
end

local function AcquireWriteLock(self)
	if self.blockers == 0 then
		self.blockers = - 1
	end

	return self.blockers < 0
end

local function WaitForWriteLock(self)
	while self.blockers > 1 and self.isLocked do
		self.isLocked.Changed:Wait() -- Yield
	end

	return AcquireWriteLock(self)
end

local function ReleaseWriteLock(self)
	local isWriteLocked = self.blockers < 0
	if isWriteLocked then
		self.blockers = 0
	end

	return isWriteLocked
end


local Semaphore = {__index={}}

local function NewSemaphore()
	return setmetatable({blockers = 0, isLocked = Instance.new("BoolValue")}, Semaphore)
end

function Semaphore.__index:StartReadBlock()
	return StartReadBlock(self)
end

function Semaphore.__index:EndReadBlock()
	return EndReadBlock(self)
end

function Semaphore.__index:AcquireWriteLock()
	return AcquireWriteLock(self)
end

function Semaphore.__index:WaitForWriteLock()
	return WaitForWriteLock(self)
end

function Semaphore.__index:ReleaseWriteLock()
	return ReleaseWriteLock(self)
end

return {
	new = NewSemaphore,
}