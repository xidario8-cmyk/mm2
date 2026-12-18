local Players=game:GetService("Players")
local TweenService=game:GetService("TweenService")
local UserInputService=game:GetService("UserInputService")
local RunService=game:GetService("RunService")
local player=Players.LocalPlayer
local playerGui=player:WaitForChild("PlayerGui")
if _G.HermureUnload then pcall(_G.HermureUnload) end
local CONFIG={Title="HERMURE - MM2",Version="v2.7.0",Scale=0.7,MaxLevel=100,LevelNames={"Level","Lvl"},PrestigeNames={"Prestige"}}
local W,H=1080,644
local function rgb(r,g,b) return Color3.fromRGB(r,g,b) end
local C={panel=rgb(22,21,26),content=rgb(16,16,18),line=rgb(44,43,48),stroke=rgb(58,57,63),btn=rgb(37,36,41),selected=rgb(38,37,42),badge=rgb(40,39,44),bar=rgb(52,51,57),accent=rgb(72,72,82),white=rgb(255,255,255),soft=rgb(188,187,193),grey=rgb(172,171,177),dim=rgb(134,133,139),danger=rgb(190,62,70)}
local FONT={Regular=Enum.Font.BuilderSans,Medium=Enum.Font.BuilderSansMedium,Bold=Enum.Font.BuilderSansBold}
local alive=true
local connections={}
local function connect(s,fn) local c=s:Connect(fn) table.insert(connections,c) return c end
local function new(class,props,parent) local o=Instance.new(class) for k,v in pairs(props) do o[k]=v end o.Parent=parent return o end
local function corner(o,r) new("UICorner",{CornerRadius=UDim.new(0,r)},o) end
local function stroke(o,color,t) new("UIStroke",{Color=color,Thickness=t or 1.5,ApplyStrokeMode=Enum.ApplyStrokeMode.Border},o) end
local function frame(parent,x,y,w,h,color,radius)
	local f=new("Frame",{Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(w,h),BackgroundColor3=color or Color3.new(),BackgroundTransparency=color and 0 or 1,BorderSizePixel=0},parent)
	if radius then corner(f,radius) end
	return f
end
local function label(parent,x,y,w,h,text,size,color,font)
	return new("TextLabel",{Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(w,h),BackgroundTransparency=1,Text=text,TextSize=size,TextColor3=color,Font=font,TextXAlignment=Enum.TextXAlignment.Left},parent)
end
local function button(parent,x,y,w,h,color,radius)
	local b=new("TextButton",{Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(w,h),BackgroundColor3=color,BorderSizePixel=0,AutoButtonColor=false,Text=""},parent)
	corner(b,radius)
	return b
end
local function tween(o,t,goal,style,dir)
	local tw=TweenService:Create(o,TweenInfo.new(t,style or Enum.EasingStyle.Quart,dir or Enum.EasingDirection.Out),goal)
	tw:Play()
	return tw
end
local function line(parent,x1,y1,x2,y2,thickness,color)
	local dx,dy=x2-x1,y2-y1
	local f=new("Frame",{AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromOffset((x1+x2)/2,(y1+y2)/2),Size=UDim2.fromOffset(math.sqrt(dx*dx+dy*dy)+thickness,thickness),Rotation=math.deg(math.atan2(dy,dx)),BackgroundColor3=color,BorderSizePixel=0},parent)
	new("UICorner",{CornerRadius=UDim.new(1,0)},f)
end
local function polar(cx,cy,count,radiusAt,startAngle)
	local p={}
	for i=0,count do
		local a=startAngle+(i%count)/count*math.pi*2
		local r=radiusAt(i%count)
		table.insert(p,cx+math.cos(a)*r)
		table.insert(p,cy+math.sin(a)*r)
	end
	return p
end
local function circle(cx,cy,r) return polar(cx,cy,24,function() return r end,0) end
local function almond()
	local p={}
	for i=0,20 do
		local t=i/20
		table.insert(p,2+20*t)
		table.insert(p,12-7*math.sin(math.pi*t))
	end
	for i=20,0,-1 do
		local t=i/20
		table.insert(p,2+20*t)
		table.insert(p,12+7*math.sin(math.pi*t))
	end
	return p
end
local ICONS={
	home={{3,10,12,3,21,10,21,21,3,21,3,10},{9,21,9,13,15,13,15,21}},
	eye={almond(),circle(12,12,3)},
	settings={polar(12,12,32,function(i) return (i%4<2) and 10 or 7.5 end,-math.pi/32),circle(12,12,3)},
	user={circle(12,7,4),{5,21,5,19,6.5,16.2,9,15,15,15,17.5,16.2,19,19,19,21}},
	award={circle(12,8.5,6.5),{8.5,14,7,22,12,19,17,22,15.5,14}},
	star={polar(12,12.5,10,function(i) return (i%2==0) and 10.5 or 4.8 end,-math.pi/2)},
	close={{5,5,19,19},{19,5,5,19}},
	minus={{4,12,20,12}},
	knife={{4,20,20,4},{6,14,10,18}},
	gun={{2,14,22,14},{4,14,4,20},{20,14,20,20},{8,10,16,10}},
	search={circle(11,10,6),{15.6,14.6,20,19}},
	coin={circle(12,12,8.5),circle(12,12,4.5)},
}
local function icon(parent,x,y,size,color,paths)
	local canvas=frame(parent,x,y,96,96)
	new("UIScale",{Scale=size/96},canvas)
	for _,p in ipairs(paths) do
		for i=1,#p-2,2 do line(canvas,p[i]*4,p[i+1]*4,p[i+2]*4,p[i+3]*4,8,color) end
	end
	return canvas
end
local function paint(canvas,color)
	for _,child in ipairs(canvas:GetChildren()) do
		if child:IsA("Frame") then child.BackgroundColor3=color end
	end
end
local LOGO_ROWS={
	{2,39.8,67.7,120.2,159.7},{4,38.2,67.6,120,159.6},{6,37,67.5,119.8,159.6},{8,34.3,67.5,119.3,159.6},{10,32.3,67.2,118.9,159.3},{12,30.6,66.8,118.5,158.9},{14,29.3,66.4,118,158.5},{16,28.1,66.1,117.6,158},{18,27.1,65.7,117.2,157.5},{20,26.2,65.3,116.9,157.1},{22,25.5,64.9,116.6,156.7},{24,24.9,64.6,116.4,156.4},{26,24.4,64.3,116.1,156.1},{28,23.9,64,115.9,155.9},{30,23.5,63.7,115.6,155.6},{32,23,63.5,115.3,155.3},{34,22.6,63.2,115,154.9},{36,22.2,62.8,114.7,154.5},{38,21.8,62.4,114.3,154},{40,21.4,62,113.9,153.6},{42,21,61.6,113.5,153.2},{44,20.6,61.2,113.1,152.9},{46,20.2,60.8,112.7,152.6},{48,19.9,60.5,112.4,152.4},{50,19.6,60.2,112.1,152.1},{52,19.4,59.9,111.8,151.9},{54,19.1,59.9,111.3,151.6},{56,19,59.9,111.1,151.5},{58,18.8,59.8,110.8,151.3},{60,17.3,150.2},{62,17.1,150},{64,16.9,149.8},{66,16.6,149.4},{68,16.3,149.1},{70,16,148.7},{72,15.8,148.4},{74,15.6,148.2},{76,15.3,148},{78,14.9,147.8},{80,14.5,147.6},{82,14,147.4},{84,13.5,147.1},{86,13.1,146.8},{88,12.9,146.6},{90,12.7,146.5},{92,11.8,53.5,103.2,145.2},{94,11.8,53.1,103.1,145},{96,11.6,52.9,103,144.9},{98,11.3,52.2,102.9,144.6},{100,10.9,51.9,102.5,144.4},{102,10.5,51.6,102.1,144.1},{104,10,51.3,101.7,143.9},{106,9.5,50.9,101.3,143.6},{108,9.1,50.5,100.9,143.4},{110,8.7,50,100.6,143.1},{112,8.4,49.5,100.2,142.8},{114,8.1,49,99.9,142.4},{116,7.9,48.6,99.6,142},{118,7.6,48.2,99.4,141.5},{120,7.3,47.8,99.1,141},{122,6.9,47.4,98.8,140.6},{124,6.5,47,98.4,140.2},{126,6,46.5,98,139.8},{128,5.5,46,97.5,139.2},{130,5.1,45.5,97.1,138.5},{132,4.7,45,96.8,137.6},{134,4.3,44.6,96.5,136.5},{136,4,44.2,96.2,135.2},{138,3.7,43.8,96,133.8},{140,3.4,43.4,95.8,132},{142,3.3,42.8,95.7,129.8},{144,3.2,42.5,95.6,128.8},{146,3.2,42.2,95.7,127.5},{148,99,115.5},
}
local function logo(parent,x,y,size)
	local canvas=frame(parent,x,y,160,160)
	new("UIScale",{Scale=size/160},canvas)
	for _,row in ipairs(LOGO_ROWS) do
		for i=2,#row,2 do frame(canvas,row[i],row[1],row[i+1]-row[i],2.6,C.white) end
	end
end
local gui=new("ScreenGui",{Name="HermureMM2",ResetOnSpawn=false,IgnoreGuiInset=true,DisplayOrder=100,ZIndexBehavior=Enum.ZIndexBehavior.Sibling},playerGui)
local window=frame(gui,0,0,W,H,C.panel,14)
window.AnchorPoint=Vector2.new(0.5,0.5)
window.Position=UDim2.fromScale(0.5,0.5)
window.Active=true
stroke(window,C.stroke)
local windowScale=new("UIScale",{},window)
local function fitScale()
	local s=gui.AbsoluteSize
	if s.X==0 then return CONFIG.Scale end
	return math.min(CONFIG.Scale,s.X*0.95/W,s.Y*0.85/H)
end
frame(window,273,85,W-273,H-85,C.content,14)
frame(window,273,85,W-273,20,C.content)
frame(window,273,85,20,H-85,C.content)
frame(window,0,84,W,2,C.line)
frame(window,272,86,2,H-86,C.line)
local header=frame(window,0,0,W,84)
header.Active=true
logo(header,29,23,40)
local titleRow=frame(header,86,0,600,84)
new("UIListLayout",{FillDirection=Enum.FillDirection.Horizontal,VerticalAlignment=Enum.VerticalAlignment.Center,SortOrder=Enum.SortOrder.LayoutOrder,Padding=UDim.new(0,14)},titleRow)
local title=label(titleRow,0,0,0,40,CONFIG.Title,33,C.white,FONT.Bold)
title.AutomaticSize=Enum.AutomaticSize.X
title.LayoutOrder=1
local badge=label(titleRow,0,0,69,32,CONFIG.Version,19,C.grey,FONT.Medium)
badge.LayoutOrder=2
badge.TextXAlignment=Enum.TextXAlignment.Center
badge.BackgroundColor3=C.badge
badge.BackgroundTransparency=0
corner(badge,16)
local roundBadge=label(titleRow,0,0,118,32,"DETECTING",19,C.grey,FONT.Medium)
roundBadge.LayoutOrder=3
roundBadge.TextXAlignment=Enum.TextXAlignment.Center
roundBadge.BackgroundColor3=C.badge
roundBadge.BackgroundTransparency=0
corner(roundBadge,16)
local minButton=button(header,W-123,21,41,41,C.btn,8)
stroke(minButton,C.stroke)
icon(minButton,9,9,23,C.soft,ICONS.minus)
local closeButton=button(header,W-70,21,41,41,C.btn,8)
stroke(closeButton,C.stroke)
icon(closeButton,9,9,23,C.soft,ICONS.close)
for _,b in ipairs({minButton,closeButton}) do
	connect(b.MouseEnter,function() tween(b,0.12,{BackgroundColor3=C.accent}) end)
	connect(b.MouseLeave,function() tween(b,0.12,{BackgroundColor3=C.btn}) end)
end
frame(window,296,108,5,32,C.bar,3)
local pageTitle=label(window,314,108,300,32,"HOME",28,C.white,FONT.Bold)
local pages={}
for _,name in ipairs({"Home","Visual","Searcher","Murderer","Sheriff","Autofarm","Player","Settings"}) do pages[name]=frame(window,0,0,W,H) end
local home=pages.Home
local viewport=new("ViewportFrame",{Position=UDim2.fromOffset(342,158),Size=UDim2.fromOffset(240,432),BackgroundTransparency=1,Ambient=rgb(185,185,192),LightColor=rgb(255,250,245),LightDirection=Vector3.new(-0.5,-0.7,1)},home)
local world=new("WorldModel",{},viewport)
local camera=new("Camera",{FieldOfView=25},viewport)
viewport.CurrentCamera=camera
icon(home,600,195,26,C.grey,ICONS.user)
label(home,634,196,300,24,"USER PROFILE",22,C.soft,FONT.Bold)
frame(home,600,236,450,2,C.line)
local displayName=label(home,600,254,450,66,player.DisplayName,62,C.white,FONT.Bold)
displayName.TextScaled=true
new("UITextSizeConstraint",{MaxTextSize=62},displayName)
label(home,600,325,450,28,"@"..player.Name,24,C.grey,FONT.Regular)
frame(home,600,385,450,2,C.line)
label(home,600,409,300,24,"Lvl MM2",21,C.dim,FONT.Regular)
icon(home,600,442,26,C.white,ICONS.award)
local levelText=label(home,634,441,420,28,"Level —",25,C.white,FONT.Bold)
label(home,600,493,300,24,"Prestige",21,C.dim,FONT.Regular)
icon(home,600,525,26,C.white,ICONS.star)
local prestigeText=label(home,634,524,420,28,"Prestige —",25,C.white,FONT.Bold)
connect(player:GetPropertyChangedSignal("DisplayName"),function() displayName.Text=player.DisplayName end)
local flags={}
-- ═══════ SETTINGS REGISTRY ═══════
-- Every toggle / slider / visual flag registers itself here so the config
-- system on the Settings page can capture and restore the whole setup.
local registry={}
local function registerSetting(name,getter,setter,default)
        if not name then return end
        registry[name]={get=getter,set=setter,default=default}
end
local function snapshotSettings()
        local out={}
        for name,r in pairs(registry) do
                local ok,v=pcall(r.get)
                if ok and v~=nil then out[name]=v end
        end
        return out
end
local function applySettings(tbl)
        if type(tbl)~="table" then return 0 end
        local n=0
        for name,r in pairs(registry) do
                if tbl[name]~=nil and r.set then
                        if pcall(r.set,tbl[name]) then n=n+1 end
                end
        end
        return n
end
local function resetAllSettings()
        local n=0
        for name,r in pairs(registry) do
                if r.set and pcall(r.set,r.default) then n=n+1 end
        end
        return n
end
local allDropdowns={}
local function closeAllDropdowns()
	for _,d in ipairs(allDropdowns) do pcall(function() d.listFrame.Visible=false end) end
end

local applyXray,restoreXray

-- ═══════ ROUND / LOBBY DETECTION ═══════
local isInRound,amInRound
do
-- No hardcoded map data: the lobby anchor is LEARNED from observation.
--   * every character spawn/respawn in MM2 happens in the lobby, so each
--     spawn position is a lobby candidate
--   * at round start/end many players are teleported simultaneously; the
--     clustered side of the jump is the lobby
local lobbyCenter=nil
local LOBBY_RADIUS=200
local lastPositions={}
local spawnCandidates={}
local function clusterCenter(points)
        local clusters={}
        for _,pt in ipairs(points) do
                local placed=false
                for _,cl in ipairs(clusters) do
                        if (pt-cl.center).Magnitude<150 then
                                cl.points[#cl.points+1]=pt
                                local sum=Vector3.zero
                                for _,v in ipairs(cl.points) do sum=sum+v end
                                cl.center=sum/#cl.points
                                placed=true
                                break
                        end
                end
                if not placed then clusters[#clusters+1]={center=pt,points={pt}} end
        end
        local best=nil
        for _,cl in ipairs(clusters) do
                if #cl.points>=2 and (not best or #cl.points>#best.points) then best=cl end
        end
        return best and best.center or nil
end
local function rememberSpawn(p)
        task.spawn(function()
                local t0=os.clock()
                local root=nil
                while alive and os.clock()-t0<6 do
                        local c=p.Character
                        root=c and c:FindFirstChild("HumanoidRootPart")
                        if root then break end
                        task.wait(0.25)
                end
                if alive and root then
                        table.insert(spawnCandidates,root.Position)
                        if #spawnCandidates>50 then table.remove(spawnCandidates,1) end
                end
        end)
end
connect(player.CharacterAdded,function() rememberSpawn(player) end)
connect(Players.PlayerAdded,function(p)
        connect(p.CharacterAdded,function() rememberSpawn(p) end)
end)
task.spawn(function()
        while alive do
                task.wait(3)
                if not alive then break end
                if #spawnCandidates>0 then
                        local learned=clusterCenter(spawnCandidates)
                        if learned then lobbyCenter=learned end
                end
        end
end)
task.spawn(function()
        while alive do
                task.wait(1)
                if not alive then break end
                local jumps={}
                for _,p in ipairs(Players:GetPlayers()) do
                        local c=p.Character
                        local r=c and c:FindFirstChild("HumanoidRootPart")
                        if r then
                                local pos=r.Position
                                local prev=lastPositions[p]
                                lastPositions[p]=pos
                                if prev and (pos-prev).Magnitude>350 then jumps[#jumps+1]={prev,pos} end
                        else
                                lastPositions[p]=nil
                        end
                end
                if #jumps>=3 then
                        local pre={}
                        local post={}
                        for _,j in ipairs(jumps) do
                                pre[#pre+1]=j[1]
                                post[#post+1]=j[2]
                        end
                        local learned=clusterCenter(pre) or clusterCenter(post)
                        if learned then lobbyCenter=learned end
                end
        end
end)
local function inLobbyNow(p)
        if not lobbyCenter then return false end
        local c=p.Character
        local r=c and c:FindFirstChild("HumanoidRootPart")
        if not r then return true end
        local ok,pos=pcall(function() return r.Position end)
        if not ok or not pos then return false end
        return (pos-lobbyCenter).Magnitude<LOBBY_RADIUS
end
function isInRound(p)
        local c=p.Character
        if not c then return false end
        local hum=c:FindFirstChildOfClass("Humanoid")
        if not hum or hum.Health<=0 then return false end
        return not inLobbyNow(p)
end
function amInRound()
        return isInRound(player)
end
-- header badge: live display of our own round state
task.spawn(function()
        while alive do
                task.wait(0.5)
                if not alive then break end
                if not lobbyCenter then
                        roundBadge.Text="DETECTING"
                        roundBadge.TextColor3=C.grey
                elseif amInRound() then
                        roundBadge.Text="IN GAME"
                        roundBadge.TextColor3=rgb(80,220,110)
                else
                        roundBadge.Text="LOBBY"
                        roundBadge.TextColor3=C.grey
                end
        end
end)

end
-- ═══════ VISUAL PAGE ═══════
do
local visualPage=pages.Visual
label(visualPage,314,140,200,24,"ESP",20,C.white,FONT.Bold)
for i,name in ipairs({"Chams","Tracer","Hitbox","Head","Skeleton","Info","Xray"}) do
	local b=button(visualPage,314,170+(i-1)*52,200,44,C.btn,9)
	label(b,14,0,120,44,name,20,C.grey,FONT.Medium)
	local state=label(b,120,0,66,44,flags[name] and "ON" or "OFF",18,flags[name] and C.white or C.dim,FONT.Bold)
	state.TextXAlignment=Enum.TextXAlignment.Right
	local function setState(v)
		flags[name]=v==true
		state.Text=flags[name] and "ON" or "OFF"
		state.TextColor3=flags[name] and C.white or C.dim
		if name=="Xray" then
			if flags.Xray then applyXray() else restoreXray() end
		end
	end
	registerSetting(name,function() return flags[name]==true end,setState,false)
	connect(b.Activated,function() setState(not flags[name]) end)
end

-- ============================================================
-- SEARCHER (search through every weapon found in the game)
-- The game UI is scanned for weapon names (knives & guns), everything
-- lands in one searchable list: type in the box, filter by category,
-- click a row to select it and see its info.
-- ============================================================
local weaponCatalog={}
local weaponCat="All"
local selectedWeaponName=nil

local searcherPage=pages.Searcher
label(searcherPage,314,140,300,24,"WEAPON SEARCHER",20,C.white,FONT.Bold)
label(searcherPage,830,140,220,24,"INFO",20,C.white,FONT.Bold)
frame(searcherPage,815,150,2,H-180,C.line)

local weaponStatusLabel=label(searcherPage,314,216,490,20,"Collecting weapons...",16,C.dim,FONT.Regular)
local function weaponSetStatus(text)
	weaponStatusLabel.Text=text
	weaponStatusLabel.TextColor3=C.soft
end

local weaponBox=new("TextBox",{
	Position=UDim2.fromOffset(314,170),Size=UDim2.fromOffset(300,40),
	BackgroundColor3=C.btn,BorderSizePixel=0,Text="",TextColor3=C.white,
	TextSize=18,Font=FONT.Medium,TextXAlignment=Enum.TextXAlignment.Left,
	ClearTextOnFocus=false,PlaceholderText="Search a weapon...",
	PlaceholderColor3=C.dim,
},searcherPage)
corner(weaponBox,9)
new("UIPadding",{PaddingLeft=UDim.new(0,12),PaddingRight=UDim.new(0,12)},weaponBox)

local chipAll=button(searcherPage,622,175,64,30,C.selected,7)
local chipAllT=label(chipAll,0,0,64,30,"All",16,C.white,FONT.Medium)
chipAllT.TextXAlignment=Enum.TextXAlignment.Center
local chipKnives=button(searcherPage,692,175,86,30,C.btn,7)
local chipKnivesT=label(chipKnives,0,0,86,30,"Knives",16,C.grey,FONT.Medium)
chipKnivesT.TextXAlignment=Enum.TextXAlignment.Center
local chipGuns=button(searcherPage,784,175,70,30,C.btn,7)
local chipGunsT=label(chipGuns,0,0,70,30,"Guns",16,C.grey,FONT.Medium)
chipGunsT.TextXAlignment=Enum.TextXAlignment.Center

local selectedNameLabel=label(searcherPage,830,170,220,50,"-",24,C.white,FONT.Bold)
selectedNameLabel.TextWrapped=true
new("UITextSizeConstraint",{MaxTextSize=24},selectedNameLabel)
local selectedInfoLabel=label(searcherPage,830,226,220,130,"Click a weapon in the list to select it.",16,C.dim,FONT.Regular)
selectedInfoLabel.TextWrapped=true

local weaponList=new("ScrollingFrame",{
	Position=UDim2.fromOffset(314,242),Size=UDim2.fromOffset(490,330),
	BackgroundColor3=C.content,BorderSizePixel=0,ScrollBarThickness=5,
	CanvasSize=UDim2.new(0,0,0,0),AutomaticCanvasSize=Enum.AutomaticSize.Y,
	ClipsDescendants=true,
},searcherPage)
corner(weaponList,9)
new("UIListLayout",{Padding=UDim.new(0,3),SortOrder=Enum.SortOrder.LayoutOrder},weaponList)
new("UIPadding",{PaddingTop=UDim.new(0,4),PaddingBottom=UDim.new(0,4),PaddingLeft=UDim.new(0,4),PaddingRight=UDim.new(0,4)},weaponList)

local weaponNameBlocklist={
	common=true,uncommon=true,rare=true,unique=true,legendary=true,godly=true,
	ancient=true,vintage=true,classic=true,exotic=true,
	level=true,prestige=true,coins=true,gems=true,credits=true,cash=true,
	money=true,shop=true,store=true,inventory=true,profile=true,settings=true,
	sounds=true,music=true,crates=true,crate=true,cases=true,case=true,
	keys=true,key=true,unboxing=true,trading=true,trades=true,trade=true,
	craft=true,crafting=true,weapons=true,knives=true,guns=true,items=true,
	item=true,chance=true,chances=true,owned=true,equipped=true,equip=true,
	back=true,close=true,exit=true,container=true,scrollingframe=true,
	frame=true,main=true,current=true,newitem=true,itemname=true,label=true,
	textlabel=true,button=true,image=true,icon=true,viewcontents=true,
	medium=true,left=true,right=true,top=true,bottom=true,title=true,
	header=true,footer=true,page=true,pages=true,tab=true,tabs=true,
	category=true,categories=true,sort=true,filter=true,search=true,
	searchbox=true,price=true,cost=true,buy=true,purchase=true,robux=true,
	free=true,daily=true,claim=true,gift=true,gifts=true,rewards=true,
	reward=true,quest=true,quests=true,play=true,start=true,leave=true,
	continue=true,playtime=true,wins=true,round=true,mystery=true,
	murder=true,sheriff=true,innocent=true,hero=true,murderer=true,
}

local function looksLikeWeaponName(s)
	s=(s or ""):gsub("^%s+",""):gsub("%s+$","")
	if #s<3 or #s>34 then return false end
	if s:find("%%") or s:find("/") or s:find("=") then return false end
	if not s:match("^[A-Za-z0-9 '%-%.!]+$") then return false end
	local lower=s:lower()
	for _,bad in ipairs({"level","prestige","coins","gems","credits","robux","chance","owned","equipped","fps","ping"}) do
		if lower:find(bad,1,true) then return false end
	end
	if weaponNameBlocklist[lower] then return false end
	local alpha=lower:gsub("%d+$","")
	if weaponNameBlocklist[alpha] then return false end
	local digits=s:gsub("%D","")
	if #s-#digits<2 then return false end
	return true
end

local function noteWeapon(raw,inst)
	if not raw then return end
	raw=raw:gsub("^%s+",""):gsub("%s+$","")
	if not looksLikeWeaponName(raw) then return end
	if Players:FindFirstChild(raw) then return end
	local cat="Other"
	local ok,path=pcall(function() return inst:GetFullName():lower() end)
	if ok and path then
		if path:find("knife") or path:find("kniv") then cat="Knife"
		elseif path:find("gun") or path:find("revolver") or path:find("pistol") then cat="Gun" end
	end
	local prev=weaponCatalog[raw]
	if prev=="Knife" or prev=="Gun" then return end
	weaponCatalog[raw]=cat
end

local function countCatalog()
	local n=0
	for _ in pairs(weaponCatalog) do n=n+1 end
	return n
end

local function collectWeaponCatalog()
	local ok,descendants=pcall(function() return playerGui:GetDescendants() end)
	if not ok or not descendants then return end
	local scanned=0
	for _,inst in ipairs(descendants) do
		scanned=scanned+1
		if scanned>40000 then break end
		if typeof(inst)=="Instance" and inst.Parent~=nil and not inst:IsDescendantOf(gui) then
			if inst:IsA("TextLabel") or inst:IsA("TextButton") then
				local okT,t=pcall(function() return inst.Text end)
				if okT and t and t~="" then
					local m=t:match("^(.-)%s*%-%s*%d+%s*/%s*%d+")
					if m then noteWeapon(m,inst) end
					noteWeapon(t,inst)
				end
			end
			if inst:IsA("TextButton") or inst:IsA("ImageButton") or inst:IsA("Frame") then
				noteWeapon(inst.Name,inst)
			end
		end
		if scanned%2000==0 then task.wait() end
	end
	weaponSetStatus(countCatalog().." weapons found - search or pick one")
end

local function updateInfo()
	if selectedWeaponName then
		selectedNameLabel.Text=selectedWeaponName
		local cat=weaponCatalog[selectedWeaponName]
		local catTxt=(cat=="Knife" and "KNIFE") or (cat=="Gun" and "GUN") or "OTHER"
		selectedInfoLabel.Text="Category: "..catTxt.."\nTotal found: "..countCatalog().."\nUse the search box to filter the list."
	else
		selectedNameLabel.Text="-"
		selectedInfoLabel.Text="Click a weapon in the list to select it."
	end
end

local function rebuildWeaponList()
	for _,child in ipairs(weaponList:GetChildren()) do
		if child:IsA("TextButton") or child:IsA("TextLabel") then child:Destroy() end
	end
	local query=(weaponBox.Text or ""):lower():gsub("^%s+",""):gsub("%s+$","")
	local names={}
	for wname,cat in pairs(weaponCatalog) do
		if (weaponCat=="All" or cat==weaponCat) and (query=="" or wname:lower():find(query,1,true)) then
			names[#names+1]={name=wname,cat=cat}
		end
	end
	table.sort(names,function(a,b) return a.name:lower()<b.name:lower() end)
	local shown=0
	for _,e in ipairs(names) do
		if shown>=300 then break end
		shown=shown+1
		local row=button(weaponList,0,0,478,34,C.btn,6)
		row.Size=UDim2.new(1,0,0,34)
		row.LayoutOrder=shown
		local isSel=(e.name==selectedWeaponName)
		row.BackgroundColor3=isSel and C.selected or C.btn
		local nm=label(row,10,0,330,34,e.name,17,C.white,FONT.Regular)
		nm.TextTruncate=Enum.TextTruncate.AtEnd
		local tag=label(row,352,0,116,34,e.cat=="Knife" and "KNIFE" or e.cat=="Gun" and "GUN" or "",15,C.grey,FONT.Bold)
		tag.TextXAlignment=Enum.TextXAlignment.Right
		connect(row.MouseEnter,function() row.BackgroundColor3=C.selected end)
		connect(row.MouseLeave,function() row.BackgroundColor3=isSel and C.selected or C.btn end)
		connect(row.Activated,function()
			selectedWeaponName=e.name
			updateInfo()
			rebuildWeaponList()
			weaponSetStatus("Selected: "..e.name)
		end)
	end
	if shown==0 then
		label(weaponList,12,6,450,24,query=="" and "No weapons found yet..." or ("No match: "..query),16,C.dim,FONT.Regular)
	end
end

local function updateChips()
	chipAll.BackgroundColor3=weaponCat=="All" and C.selected or C.btn
	chipAllT.TextColor3=weaponCat=="All" and C.white or C.grey
	chipKnives.BackgroundColor3=weaponCat=="Knife" and C.selected or C.btn
	chipKnivesT.TextColor3=weaponCat=="Knife" and C.white or C.grey
	chipGuns.BackgroundColor3=weaponCat=="Gun" and C.selected or C.btn
	chipGunsT.TextColor3=weaponCat=="Gun" and C.white or C.grey
end
connect(chipAll.Activated,function() weaponCat="All" updateChips() rebuildWeaponList() end)
connect(chipKnives.Activated,function() weaponCat="Knife" updateChips() rebuildWeaponList() end)
connect(chipGuns.Activated,function() weaponCat="Gun" updateChips() rebuildWeaponList() end)
connect(weaponBox:GetPropertyChangedSignal("Text"),rebuildWeaponList)
updateChips()
rebuildWeaponList()
updateInfo()
task.spawn(function()
	task.wait(1)
	if alive then
		pcall(collectWeaponCatalog)
		rebuildWeaponList()
		updateInfo()
	end
end)

label(window,22,108,200,24,"CATEGORIES",19,C.dim,FONT.Medium)
local tabs={}
local function selectTab(name)
	closeAllDropdowns()
	for tabName,t in pairs(tabs) do
		local on=tabName==name
		t.dot.Visible=on
		t.button.BackgroundColor3=on and C.selected or C.btn
		t.button.BackgroundTransparency=(on or t.hasBackground) and 0 or 1
		t.text.TextColor3=on and C.white or t.idleText
		paint(t.icon,on and C.white or C.grey)
	end
	for pageName,page in pairs(pages) do page.Visible=pageName==name end
	pageTitle.Text=string.upper(name)
end
local function makeTab(name,y,iconName,hasBackground,idleText)
	local b=button(window,22,y,228,49,C.btn,9)
	tabs[name]={button=b,dot=frame(b,11,21,8,8,C.white,4),icon=icon(b,30,13,23,C.grey,ICONS[iconName]),text=label(b,63,0,150,49,name,23,C.grey,FONT.Medium),hasBackground=hasBackground,idleText=idleText or C.grey}
	connect(b.Activated,function() selectTab(name) end)
end
makeTab("Home",144,"home",false)
makeTab("Visual",199,"eye",false)
makeTab("Searcher",254,"search",false)
makeTab("Murderer",309,"knife",false)
makeTab("Sheriff",364,"gun",false)
makeTab("Autofarm",419,"coin",false)
makeTab("Player",474,"user",false)
makeTab("Settings",573,"settings",true,C.soft)

selectTab("Home")

end
-- ═══════ HELPERS ═══════
local firetouchinterestFn = firetouchinterest or _G.firetouchinterest
local mousemoverelFn = mousemoverel or _G.mousemoverel
local mouse1clickFn = mouse1click or _G.mouse1click

local lastCharacter,lastSignature
local function signature(character)
	local parts={}
	for _,d in ipairs(character:GetDescendants()) do
		if not d:FindFirstAncestorWhichIsA("Tool") then
			local info
			if d:IsA("MeshPart") then info=d.MeshId..d.TextureID..tostring(d.Color)
			elseif d:IsA("BasePart") then info=tostring(d.Color)..tostring(d.Size)
			elseif d:IsA("Shirt") then info=d.ShirtTemplate
			elseif d:IsA("Pants") then info=d.PantsTemplate
			elseif d:IsA("ShirtGraphic") then info=d.Graphic
			elseif d:IsA("Decal") then info=d.Texture
			elseif d:IsA("SpecialMesh") then info=d.MeshId..d.TextureId end
			if info then table.insert(parts,d.Name..info) end
		end
	end
	table.sort(parts)
	return table.concat(parts,"|")
end
local function buildAvatar(character)
	if not character:FindFirstChild("HumanoidRootPart") then return false end
	local wasArchivable=character.Archivable
	character.Archivable=true
	local clone=character:Clone()
	character.Archivable=wasArchivable
	if not clone then return false end
	for _,d in ipairs(clone:GetDescendants()) do
		if d:IsA("BaseScript") or d:IsA("ModuleScript") or d:IsA("Tool") or d:IsA("Sound") or d:IsA("ForceField") or d:IsA("ParticleEmitter") or d:IsA("BillboardGui") then
			d:Destroy()
		elseif d:IsA("BasePart") then
			d.Anchored=d.Name=="HumanoidRootPart"
		elseif d:IsA("Motor6D") then
			d.Transform=CFrame.new()
		elseif d:IsA("Humanoid") then
			d.DisplayDistanceType=Enum.HumanoidDisplayDistanceType.None
			d.HealthDisplayType=Enum.HumanoidHealthDisplayType.AlwaysOff
		end
	end
	world:ClearAllChildren()
	local root=clone:FindFirstChild("HumanoidRootPart")
	if not root then return false end
	clone.PrimaryPart=root
	clone:PivotTo(CFrame.new())
	clone.Parent=world
	local box,size=clone:GetBoundingBox()
	local tangent=math.tan(math.rad(camera.FieldOfView/2))
	local aspect=240/432
	local distance=math.max(size.Y/2/tangent,size.X/2/(tangent*aspect))*1.04+size.Z/2
	camera.CFrame=CFrame.lookAt(box.Position+Vector3.new(0,0,-distance),box.Position)
	return true
end
local function readStat(names)
	local leaderstats=player:FindFirstChild("leaderstats")
	for _,name in ipairs(names) do
		local attribute=player:GetAttribute(name)
		if attribute~=nil then return attribute end
		local value=(leaderstats and leaderstats:FindFirstChild(name)) or player:FindFirstChild(name)
		if value and value:IsA("ValueBase") then return value.Value end
	end
	return nil
end
local function updateStats()
	local level=readStat(CONFIG.LevelNames)
	local prestige=readStat(CONFIG.PrestigeNames)
	local isMax=level and (tonumber(level) or 0)>=CONFIG.MaxLevel
	levelText.Text="Level "..tostring(level or "—")..(isMax and " [Max]" or "")
	prestigeText.Text="Prestige "..tostring(prestige or "—")
end
task.spawn(function()
	while alive do
		local ok,err=pcall(function()
			local character=player.Character
			if character then
				local sig=signature(character)
				if character~=lastCharacter or sig~=lastSignature then
					if buildAvatar(character) then lastCharacter,lastSignature=character,sig end
				end
			end
			updateStats()
		end)
		if not ok and alive then warn("[Hermure] "..tostring(err)) end
		task.wait(0.5)
	end
end)

-- ═══════ X-RAY (players rendered above all textures) ═════════
do
local function isHermureIgnored(inst)
	local cur=inst
	while cur and cur~=workspace do
		if cur:GetAttribute("HermureIgnore")==true then return true end
		cur=cur.Parent
	end
	return false
end
local xrayHighlights={}
local function addXrayHighlight(p)
        if p==player then return end
        local char=p.Character
        if not char or not char.Parent then return end
        local old=xrayHighlights[p]
        if old and old.Parent==char then return end
        if old then
                pcall(function() old:Destroy() end)
                xrayHighlights[p]=nil
        end
        local hl=Instance.new("Highlight")
        hl.Name="HermureXray"
        hl.Adornee=char
        hl.FillColor=rgb(230,55,55)
        hl.FillTransparency=0.78
        hl.OutlineColor=rgb(255,255,255)
        hl.OutlineTransparency=0
        -- AlwaysOnTop: players are drawn ABOVE every texture / wall
        hl.DepthMode=Enum.HighlightDepthMode.AlwaysOnTop
        hl.Parent=char
        xrayHighlights[p]=hl
end
applyXray=function()
        for _,p in ipairs(Players:GetPlayers()) do
                addXrayHighlight(p)
        end
end
restoreXray=function()
        for p,hl in pairs(xrayHighlights) do
                pcall(function() hl:Destroy() end)
                xrayHighlights[p]=nil
        end
        xrayHighlights={}
end
connect(Players.PlayerRemoving,function(p)
        local hl=xrayHighlights[p]
        if hl then
                pcall(function() hl:Destroy() end)
                xrayHighlights[p]=nil
        end
end)
task.spawn(function()
        while alive do
                task.wait(0.25)
                if not alive then break end
                if flags.Xray then
                        for _,p in ipairs(Players:GetPlayers()) do
                                addXrayHighlight(p)
                        end
                end
        end
end)

end
-- ═══════ ESP ═══════
local esp,roleOf,removeESP
do
local espLayer=new("Frame",{Size=UDim2.fromScale(1,1),BackgroundTransparency=1},gui)
local ROLE_COLOR={Murderer=rgb(230,55,55),Sheriff=rgb(70,140,255),Hero=rgb(255,200,40),Innocent=rgb(80,220,110)}
local SKELETON={{"Head","UpperTorso"},{"UpperTorso","LowerTorso"},{"UpperTorso","LeftUpperArm"},{"LeftUpperArm","LeftLowerArm"},{"LeftLowerArm","LeftHand"},{"UpperTorso","RightUpperArm"},{"RightUpperArm","RightLowerArm"},{"RightLowerArm","RightHand"},{"LowerTorso","LeftUpperLeg"},{"LeftUpperLeg","LeftLowerLeg"},{"LeftLowerLeg","LeftFoot"},{"LowerTorso","RightUpperLeg"},{"RightUpperLeg","RightLowerLeg"},{"RightLowerLeg","RightFoot"}}
esp={}
local roles={}
local function hasTool(p,name)
	local bp=p:FindFirstChildOfClass("Backpack")
	return (bp and bp:FindFirstChild(name)) or (p.Character and p.Character:FindFirstChild(name))
end
function roleOf(p)
	if hasTool(p,"Knife") then return "Murderer" end
	if not hasTool(p,"Gun") then return "Innocent" end
	local r=roles[p]
	if not r or r.char~=p.Character then
		local taken=false
		for other,o in pairs(roles) do
			if o.role=="Sheriff" and o.char==other.Character then taken=true end
		end
		r={role=taken and "Hero" or "Sheriff",char=p.Character}
		roles[p]=r
	end
	return r.role
end
local function setLine(f,x1,y1,x2,y2)
	local dx,dy=x2-x1,y2-y1
	f.Visible=true
	f.Position=UDim2.fromOffset((x1+x2)/2,(y1+y2)/2)
	f.Size=UDim2.fromOffset(math.sqrt(dx*dx+dy*dy),2)
	f.Rotation=math.deg(math.atan2(dy,dx))
end
local function makeESP(p)
	local e={}
	e.hl=new("Highlight",{DepthMode=Enum.HighlightDepthMode.AlwaysOnTop,FillTransparency=0.6,OutlineTransparency=0})
	e.tracer=new("Frame",{AnchorPoint=Vector2.new(0.5,0.5),BorderSizePixel=0,Size=UDim2.fromOffset(0,2)},espLayer)
	e.box=new("Frame",{AnchorPoint=Vector2.new(0.5,0.5),BackgroundTransparency=1,BorderSizePixel=0},espLayer)
	e.stroke=new("UIStroke",{Thickness=2,ApplyStrokeMode=Enum.ApplyStrokeMode.Border},e.box)
	e.hb=new("Frame",{AnchorPoint=Vector2.new(0.5,0.5),BackgroundTransparency=1,BorderSizePixel=0},espLayer)
	e.hbs=new("UIStroke",{Thickness=2,ApplyStrokeMode=Enum.ApplyStrokeMode.Border},e.hb)
	e.info=label(espLayer,0,0,260,20,"",17,C.white,FONT.Bold)
	e.info.TextXAlignment=Enum.TextXAlignment.Center
	e.bones={}
	for i=1,#SKELETON do
		e.bones[i]=new("Frame",{AnchorPoint=Vector2.new(0.5,0.5),BorderSizePixel=0,Size=UDim2.fromOffset(0,2)},espLayer)
	end
	esp[p]=e
	return e
end
function removeESP(p)
	local e=esp[p]
	if not e then return end
	e.hl:Destroy(); e.tracer:Destroy(); e.box:Destroy(); e.hb:Destroy(); e.info:Destroy()
	for _,b in ipairs(e.bones) do b:Destroy() end
	esp[p]=nil
end
local function hideESP(e)
	e.hl.Enabled=false; e.tracer.Visible=false; e.box.Visible=false; e.hb.Visible=false; e.info.Visible=false
	for _,b in ipairs(e.bones) do b.Visible=false end
end
local function drawESP(p,e,char,root,head)
	local cam=workspace.CurrentCamera
	local role=roleOf(p)
	local color=ROLE_COLOR[role]
	local rootPos=cam:WorldToViewportPoint(root.Position)
	local topPos=cam:WorldToViewportPoint(head.Position+Vector3.new(0,head.Size.Y/2,0))
	local botPos=cam:WorldToViewportPoint(root.Position-Vector3.new(0,3,0))
	local on=rootPos.Z>0
	local h=math.abs(botPos.Y-topPos.Y)
	local cx=rootPos.X
	if e.hl.Parent~=char then e.hl.Parent=char; e.hl.Adornee=char end
	e.hl.Enabled=flags.Chams==true
	e.hl.FillColor=color
	e.hl.OutlineColor=color
	e.tracer.Visible=flags.Tracer and on
	if e.tracer.Visible then
		local v=cam.ViewportSize
		setLine(e.tracer,v.X/2,v.Y/2,cx,rootPos.Y)
		e.tracer.BackgroundColor3=color
	end
	e.box.Visible=flags.Hitbox and on
	if e.box.Visible then
		e.box.Position=UDim2.fromOffset(cx,(topPos.Y+botPos.Y)/2)
		e.box.Size=UDim2.fromOffset(h/2,h)
		e.stroke.Color=color
	end
	e.hb.Visible=flags.Head and on
	if e.hb.Visible then
		local hp=cam:WorldToViewportPoint(head.Position)
		local hu=cam:WorldToViewportPoint(head.Position+Vector3.new(0,head.Size.Y/2,0))
		local hd=cam:WorldToViewportPoint(head.Position-Vector3.new(0,head.Size.Y/2,0))
		local s=math.abs(hu.Y-hd.Y)*1.2
		e.hb.Position=UDim2.fromOffset(hp.X,hp.Y)
		e.hb.Size=UDim2.fromOffset(s,s)
		e.hbs.Color=color
	end
	for i,pair in ipairs(SKELETON) do
		local bone=e.bones[i]
		local a,b=char:FindFirstChild(pair[1]),char:FindFirstChild(pair[2])
		if flags.Skeleton and on and a and b then
			local pa,pb=cam:WorldToViewportPoint(a.Position),cam:WorldToViewportPoint(b.Position)
			setLine(bone,pa.X,pa.Y,pb.X,pb.Y)
			bone.BackgroundColor3=color
		else bone.Visible=false end
	end
	e.info.Visible=flags.Info and on
	if e.info.Visible then
		local dist=math.floor((root.Position-cam.CFrame.Position).Magnitude)
		e.info.Position=UDim2.fromOffset(cx-130,topPos.Y-24)
		e.info.Text=p.Name.." · "..role.." · "..dist.."m"
		e.info.TextColor3=color
	end
end
connect(RunService.RenderStepped,function()
	for p in pairs(esp) do if p.Parent~=Players then removeESP(p) end end
	for _,p in ipairs(Players:GetPlayers()) do
		if p~=player then
			local e=esp[p] or makeESP(p)
			local char=p.Character
			local root=char and char:FindFirstChild("HumanoidRootPart")
			local head=char and char:FindFirstChild("Head")
			local hum=char and char:FindFirstChildOfClass("Humanoid")
			if root and head and hum and hum.Health>0 then drawESP(p,e,char,root,head) else hideESP(e) end
		end
	end
end)

end
-- ═══════ SHARED TOGGLES / ACTIONS ═══════
local toggleHandles={}
local conflictMap={}
local function addConflict(a,b)
	conflictMap[a]=conflictMap[a] or {}
	table.insert(conflictMap[a],b)
	conflictMap[b]=conflictMap[b] or {}
	table.insert(conflictMap[b],a)
end
-- FEATURES THAT FIGHT EACH OTHER: turning one ON automatically turns the
-- others OFF, so two options can never pull the character in opposite
-- directions at the same time.
addConflict("Auto Kill All","Farm Auto Kill All")
addConflict("Auto Kill All","Auto Shoot Murderer")
addConflict("Farm Auto Kill All","Auto Shoot Murderer")
addConflict("Farm Auto Collect Coin","Fly")
addConflict("Farm Auto Collect Coin","Follow")
addConflict("Auto Grab Gun","Farm Auto Grab Gun")
local function resolveConflicts(regKey)
	local list=conflictMap[regKey]
	if not list then return end
	for _,other in ipairs(list) do
		local h=toggleHandles[other]
		if h and h.getValue() then h.setValue(false) end
	end
end
local function makeToggle(page,x,y,w,name,onChange,regKey)
	regKey=regKey or name
	local b=button(page,x,y,w,44,C.btn,9)
	label(b,14,0,w-80,44,name,20,C.grey,FONT.Medium)
	local state=label(b,w-66,0,52,44,"OFF",18,C.dim,FONT.Bold)
	state.TextXAlignment=Enum.TextXAlignment.Right
	local enabled=false
	local function update(v)
		enabled=v
		state.Text=enabled and "ON" or "OFF"
		state.TextColor3=enabled and C.white or C.dim
		if enabled then resolveConflicts(regKey) end
	end
	registerSetting(regKey,function() return enabled end,function(v)
		update(v==true)
		if onChange then onChange(enabled) end
	end,false)
	connect(b.Activated,function()
		update(not enabled)
		if onChange then onChange(enabled) end
	end)
	local handle={button=b,setValue=function(v) update(v); if onChange then onChange(enabled) end end,getValue=function() return enabled end}
	toggleHandles[regKey]=handle
	return handle
end
local function makeAction(page,x,y,w,name,callback)
	local b=button(page,x,y,w,44,C.btn,9)
	local t=label(b,0,0,w,44,name,20,C.white,FONT.Medium)
	t.TextXAlignment=Enum.TextXAlignment.Center
	connect(b.Activated,function() if callback then pcall(callback) end end)
	return b
end
local function makeSlider(parent,x,y,w,minVal,maxVal,defaultVal,labelText,onChanged)
	local sliderW=w-28
	label(parent,x,y,sliderW,24,labelText,19,C.grey,FONT.Medium)
	local valueLabel=label(parent,x,y,sliderW,24,tostring(defaultVal),19,C.white,FONT.Bold)
	valueLabel.TextXAlignment=Enum.TextXAlignment.Right
	local resetBtn=button(parent,x+w-22,y+1,22,22,C.selected,5)
	local resetTxt=label(resetBtn,0,0,22,22,"R",15,C.white,FONT.Bold)
	resetTxt.TextXAlignment=Enum.TextXAlignment.Center
	local track=new("Frame",{Position=UDim2.fromOffset(x,y+32),Size=UDim2.fromOffset(sliderW,6),BackgroundColor3=C.bar,BorderSizePixel=0},parent)
	corner(track,3)
	local fill=new("Frame",{Position=UDim2.fromOffset(0,0),Size=UDim2.new((defaultVal-minVal)/(maxVal-minVal),0,1,0),BackgroundColor3=C.white,BorderSizePixel=0},track)
	corner(fill,3)
	local thumb=new("Frame",{Position=UDim2.new((defaultVal-minVal)/(maxVal-minVal),0,0.5,0),Size=UDim2.fromOffset(14,14),AnchorPoint=Vector2.new(0.5,0.5),BackgroundColor3=C.white,BorderSizePixel=0},track)
	corner(thumb,7)
	local currentValue=defaultVal
	local dragging=false
	local function applyValue(v)
		v=math.clamp(v,minVal,maxVal)
		currentValue=math.floor(v+0.5)
		local rel=(currentValue-minVal)/(maxVal-minVal)
		fill.Size=UDim2.new(rel,0,1,0)
		thumb.Position=UDim2.new(rel,0,0.5,0)
		valueLabel.Text=tostring(currentValue)
		if onChanged then onChanged(currentValue) end
	end
	local function setFromX(xPos)
		local rel=(xPos-track.AbsolutePosition.X)/track.AbsoluteSize.X
		applyValue(minVal+(maxVal-minVal)*math.clamp(rel,0,1))
	end
	connect(track.InputBegan,function(input)
		if input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch then
			dragging=true
			setFromX(input.Position.X)
		end
	end)
	connect(UserInputService.InputChanged,function(input)
		if dragging and (input.UserInputType==Enum.UserInputType.MouseMovement or input.UserInputType==Enum.UserInputType.Touch) then
			setFromX(input.Position.X)
		end
	end)
	connect(UserInputService.InputEnded,function(input)
		if input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch then dragging=false end
	end)
	connect(resetBtn.Activated,function() applyValue(defaultVal) end)
	registerSetting(labelText,function() return currentValue end,function(v) applyValue(tonumber(v) or defaultVal) end,defaultVal)
	return {getValue=function() return currentValue end,setValue=applyValue}
end

-- ═══════ MURDERER ═══════
local function hasKnife()
	if not player.Character then return false end
	if player.Character:FindFirstChild("Knife") then return true end
	local bp=player:FindFirstChildOfClass("Backpack")
	return bp and bp:FindFirstChild("Knife")~=nil
end
local function hasKnifeEquipped()
	return player.Character and player.Character:FindFirstChild("Knife")~=nil
end
local function hasGun()
	if not player.Character then return false end
	if player.Character:FindFirstChild("Gun") then return true end
	local bp=player:FindFirstChildOfClass("Backpack")
	return bp and bp:FindFirstChild("Gun")~=nil
end
local function equipKnife()
	if not player.Character then return end
	if player.Character:FindFirstChild("Knife") then return end
	local bp=player:FindFirstChildOfClass("Backpack")
	if bp and bp:FindFirstChild("Knife") then
		local hum=player.Character:FindFirstChildOfClass("Humanoid")
		if hum then pcall(function() hum:EquipTool(bp.Knife) end) end
	end
end
local function equipGun()
	if not player.Character then return nil end
	if player.Character:FindFirstChild("Gun") then return player.Character.Gun end
	local bp=player:FindFirstChildOfClass("Backpack")
	if bp and bp:FindFirstChild("Gun") then
		local gun=bp.Gun
		local hum=player.Character:FindFirstChildOfClass("Humanoid")
		if hum then pcall(function() hum:EquipTool(gun) end) end
		return gun
	end
	return nil
end
local function getKnifeHandle()
	if not player.Character then return nil end
	local knife=player.Character:FindFirstChild("Knife")
	if knife and knife:FindFirstChild("Handle") then return knife.Handle end
	local bp=player:FindFirstChildOfClass("Backpack")
	if bp then
		local k=bp:FindFirstChild("Knife")
		if k and k:FindFirstChild("Handle") then return k.Handle end
	end
	return nil
end
local function getToolHandle(tool)
	if tool and tool.Parent and tool:FindFirstChild("Handle") then return tool.Handle end
	return getKnifeHandle()
end
local function touchKill(targetChar,tool)
	if not firetouchinterestFn then return false end
	local handle=getToolHandle(tool)
	if not handle then return false end
	for _,name in ipairs({"Head","UpperTorso","Torso","LowerTorso","HumanoidRootPart","LeftUpperArm","RightUpperArm","LeftUpperLeg","RightUpperLeg"}) do
		local part=targetChar:FindFirstChild(name)
		if part then
			pcall(firetouchinterestFn,handle,part,1)
			task.wait(0.005)
			pcall(firetouchinterestFn,handle,part,0)
			task.wait(0.005)
		end
	end
	return true
end
local killSequenceBusy=false
local mouse=player:GetMouse()
local function flatForward()
	local cam=workspace.CurrentCamera
	local lv=(cam and cam.CFrame.LookVector) or Vector3.new(0,0,-1)
	local flat=Vector3.new(lv.X,0,lv.Z)
	if flat.Magnitude<0.05 then
		local r=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
		if r then
			local lv2=r.CFrame.LookVector
			flat=Vector3.new(lv2.X,0,lv2.Z)
		end
	end
	if flat.Magnitude<0.05 then flat=Vector3.new(0,0,-1) end
	return flat.Unit
end
local function aimCameraToCursor(cam,aimPos)
	-- rotate the camera so the target ends up EXACTLY under the current
	-- mouse position: wherever the cursor was before, the shot now points
	-- at the target (v2.6: 10 passes, real frame waits, tight tolerance,
	-- so the throw / the shot can not fly off somewhere else)
	local vp=cam.ViewportSize
	if not vp or vp.X<=0 or vp.Y<=0 then return end
	local fovV=math.rad(cam.FieldOfView)
	local fovH=2*math.atan(math.tan(fovV/2)*(vp.X/math.max(vp.Y,1)))
	for _=1,10 do
		local sp=cam:WorldToViewportPoint(aimPos)
		if not sp then break end
		local dx=sp.X-mouse.X
		local dy=sp.Y-mouse.Y
		if math.abs(dx)<4 and math.abs(dy)<4 then break end
		local rx=math.clamp(-dy/vp.Y*fovV,-0.35,0.35)
		local ry=math.clamp(-dx/vp.X*fovH,-0.35,0.35)
		cam.CFrame=cam.CFrame*CFrame.Angles(rx,ry,0)
		RunService.RenderStepped:Wait()
	end
end
local function clickKill(targetChar,tool)
	local cam=workspace.CurrentCamera
	if not cam or not targetChar then return end
	local root=targetChar:FindFirstChild("HumanoidRootPart")
	if not root then return end
	-- aim at the TORSO (bigger hitbox, head only as last resort)
	local aimPos=root.Position
	for _,pname in ipairs({"UpperTorso","Torso","LowerTorso"}) do
		local pp=targetChar:FindFirstChild(pname)
		if pp then aimPos=pp.Position break end
	end
	-- hide our own menu for the split second of the shot: the click must
	-- never land on the GUI, wherever the cursor was before
	local guiWas=gui.Enabled
	pcall(function() gui.Enabled=false end)
	-- 1) put the victim in the middle of the view
	pcall(function() cam.CFrame=CFrame.lookAt(cam.CFrame.Position,aimPos) end)
	RunService.RenderStepped:Wait()
	-- 2) move the real cursor onto the victim (2 correction passes)
	local sp=cam:WorldToViewportPoint(aimPos)
	if sp then
		if mousemoverelFn then
			for _=1,2 do
				pcall(mousemoverelFn,sp.X-mouse.X,sp.Y-mouse.Y)
				RunService.RenderStepped:Wait()
				sp=cam:WorldToViewportPoint(aimPos)
				if not sp then break end
				if math.abs(sp.X-mouse.X)<6 and math.abs(sp.Y-mouse.Y)<6 then break end
			end
		end
		-- 3) cursor did not land on the victim? rotate the camera instead so
		--    the victim sits UNDER the cursor: the shot can not miss
		if sp and (math.abs(sp.X-mouse.X)>=6 or math.abs(sp.Y-mouse.Y)>=6) then
			pcall(aimCameraToCursor,cam,aimPos)
		end
	end
	-- 4) fire through every input channel available on this executor
	if tool then pcall(function() tool:Activate() end) end
	if mouse1clickFn then pcall(mouse1clickFn) end
	pcall(function()
		local vu=game:GetService("VirtualUser")
		vu:CaptureController()
		vu:SetMouseButtonState(1,true)
		task.wait()
		vu:SetMouseButtonState(1,false)
	end)
	task.wait(0.1)
	pcall(function() gui.Enabled=guiWas end)
end
-- ============================================================
-- SHOOT RETARGET (v2.6 fix: shots that never arrived on the target)
-- MM2 fires through the "ShootGun" RemoteFunction and passes the aim
-- position as 2nd argument. We hook __namecall once: whenever a shot
-- goes out while we force a target, args[2] is rewritten to the
-- victim's torso (with a little velocity prediction), so the shot
-- ALWAYS arrives on the victim, no matter where the cursor was.
-- ============================================================
local forceAimTarget=nil
local shootRemoteCache=nil
local shootArgsCount=0
local shootArgsSample={}
local shootHookDone=false
local function installShootHook()
	if shootHookDone then return end
	shootHookDone=true
	if type(hookmetamethod)~="function" then return end
	pcall(function()
		local __namecall
		__namecall=hookmetamethod(game,"__namecall",function(self,...)
			local args={...}
			local okM,method=false,nil
			if type(getnamecallmethod)=="function" then okM,method=pcall(getnamecallmethod) end
			if okM and typeof(self)=="Instance" and self.Name=="ShootGun" and method=="InvokeServer" then
				shootRemoteCache=self
				shootArgsCount=#args
				for i=1,#args do shootArgsSample[i]=args[i] end
				if forceAimTarget and forceAimTarget.Parent then
					local r2=forceAimTarget:FindFirstChild("HumanoidRootPart") or forceAimTarget.PrimaryPart
					if r2 then
						local vel=r2.AssemblyLinearVelocity
						args[2]=r2.Position+Vector3.new(vel.X*0.05,0,vel.Z*0.05)
					end
				end
			end
			return __namecall(self,unpack(args))
		end)
	end)
end
pcall(installShootHook)
-- ============================================================
-- GUN FIRE RESOLUTION (v2.7: rewritten and unit-tested)
-- The kill is a real routine now, not one blind shot: the muzzle
-- origin and the victim torso aim are computed by helpers, the
-- shot is validated (origin exists, distance sane) BEFORE it is
-- sent, and the sequence repeats until the victim is REALLY dead.
-- ============================================================
local function gunMuzzle(tool)
	if tool and tool:IsA("Tool") then
		local h=tool:FindFirstChild("Handle")
		if h then return h.Position end
	end
	local myRoot=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	return myRoot and myRoot.Position or nil
end
local function victimAim(targetChar)
	local root=targetChar and targetChar:FindFirstChild("HumanoidRootPart")
	if not root then return nil,nil end
	-- aim at the TORSO (bigger target), root as fallback
	local aim=root.Position
	for _,pname in ipairs({"UpperTorso","Torso","LowerTorso"}) do
		local pp=targetChar:FindFirstChild(pname)
		if pp then aim=pp.Position break end
	end
	-- tiny velocity prediction so a moving victim can not dodge the ray
	local vel=root.AssemblyLinearVelocity
	aim=aim+Vector3.new(vel.X*0.05,0,vel.Z*0.05)
	return aim,root
end
local function findShootRemote()
	local char=player.Character
	if char then
		local g=char:FindFirstChild("Gun")
		if g then
			local r=g:FindFirstChild("ShootGun") or g:FindFirstChildWhichIsA("RemoteFunction")
			if r then return r end
		end
	end
	local bp=player:FindFirstChildOfClass("Backpack")
	if bp then
		local g=bp:FindFirstChild("Gun")
		if g then
			local r=g:FindFirstChild("ShootGun") or g:FindFirstChildWhichIsA("RemoteFunction")
			if r then return r end
		end
	end
	if shootRemoteCache and shootRemoteCache.Parent then return shootRemoteCache end
	pcall(function()
		local rs=game:GetService("ReplicatedStorage")
		local r=rs:FindFirstChild("ShootGun",true)
		if not r then
			for _,d in ipairs(rs:GetDescendants()) do
				if d:IsA("RemoteFunction") and d.Name:lower():find("shoot") then r=d break end
			end
		end
		if not r then
			local ps=player:FindFirstChildOfClass("PlayerScripts") or player:FindFirstChild("PlayerScripts")
			if ps then r=ps:FindFirstChild("ShootGun",true) end
		end
		if r then shootRemoteCache=r end
	end)
	return shootRemoteCache
end
local function shotReachable(origin,aim)
	if not origin then return false end
	local d=(aim-origin).Magnitude
	return d>0.5 and d<600
end
local function directShoot(targetChar,tool)
	local remote=findShootRemote()
	if not remote then return false end
	local aim=victimAim(targetChar)
	if not aim then return false end
	-- origin = OUR muzzle: a POINT near our character, exactly like
	-- the real client sends. Never a direction vector.
	local origin=gunMuzzle(tool)
	if not shotReachable(origin,aim) then return false end
	local args
	if shootArgsCount>=2 then
		args={}
		for i=1,shootArgsCount do args[i]=shootArgsSample[i] end
		if typeof(args[1])=="Vector3" then args[1]=origin end
		args[2]=aim
	else
		args={origin,aim}
	end
	local ok=pcall(function() remote:InvokeServer(unpack(args)) end)
	return ok
end
-- full gun sequence: repeat DIRECT server shots (with the click
-- pipeline as backup) until the victim is REALLY dead
local function fireGunAt(targetChar,tool)
	if not targetChar then return end
	local hum=targetChar:FindFirstChildOfClass("Humanoid")
	local deadline=os.clock()+4
	for _=1,6 do
		if not hum or not hum.Parent or hum.Health<=0 then break end
		if not alive then break end
		forceAimTarget=targetChar
		pcall(directShoot,targetChar,tool)
		pcall(clickKill,targetChar,tool)
		pcall(directShoot,targetChar,tool)
		forceAimTarget=nil
		if os.clock()>deadline then break end
		task.wait(0.3)
	end
	forceAimTarget=nil
end
local function freezeInFront(targetChar,myRoot,forward,off)
        local root=targetChar and targetChar:FindFirstChild("HumanoidRootPart")
        if not root or not myRoot or not myRoot.Parent then return end
        -- FROZEN: anchored and placed right in front of us (lateral slot `off`)
        root.Anchored=true
        local pos=myRoot.Position+forward*3.5
        if off and off~=0 then
                local right=forward:Cross(Vector3.yAxis)
                if right.Magnitude>0.01 then pos=pos+right.Unit*off end
        end
        root.CFrame=CFrame.lookAt(pos,myRoot.Position)
end
local function killOne(victimChar,myRoot,forward,tool)
	local hum=victimChar and victimChar:FindFirstChildOfClass("Humanoid")
	if not hum or hum.Health<=0 then return true end
	local deadline=os.clock()+3
	local attempts=0
	while alive and os.clock()<deadline and attempts<3 do
		if not hum.Parent or hum.Health<=0 then
			-- killed: release the freeze immediately, then stop
			local rr=victimChar:FindFirstChild("HumanoidRootPart")
			if rr then pcall(function() rr.Anchored=false end) end
			return true
		end
		if not alive or not myRoot.Parent or not victimChar.Parent then break end
		-- keep the victim FROZEN right in front of us, then kill
		pcall(freezeInFront,victimChar,myRoot,forward)
		if tool and tool.Parent~=player.Character then
			local myHum=player.Character and player.Character:FindFirstChildOfClass("Humanoid")
			if myHum then pcall(function() myHum:EquipTool(tool) end) end
		end
		-- knife: touch kill + aimed click throw | gun: forced ShootGun retarget
		pcall(touchKill,victimChar,tool)
		if tool and tool.Name=="Gun" then
			pcall(fireGunAt,victimChar,tool)
		else
			pcall(clickKill,victimChar,tool)
		end
		attempts=attempts+1
		task.wait(0.45)
	end
	local lastRoot=victimChar:FindFirstChild("HumanoidRootPart")
	if lastRoot then pcall(function() lastRoot.Anchored=false end) end
	return (not hum.Parent) or hum.Health<=0
end
local function doKillAll()
        if killSequenceBusy then return end
        killSequenceBusy=true
        pcall(function()
                if not hasKnife() or not amInRound() then return end
                if not hasKnifeEquipped() then equipKnife(); task.wait(0.15) end
                local tool=player.Character and player.Character:FindFirstChild("Knife")
                if not tool then return end
                -- keep going until EVERY in-round player is dead (90s safety cap)
                local deadline=os.clock()+90
                while alive and os.clock()<deadline do
                        local myRoot=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
                        if not myRoot then break end
                        -- ONLY players actually in the round: lobby players are ignored
                        local victims={}
                        for _,p in ipairs(Players:GetPlayers()) do
                                if p~=player and isInRound(p) then table.insert(victims,p.Character) end
                        end
                        if #victims==0 then break end
                        local forward=flatForward()
                        -- ALL victims frozen ON THE SAME SPOT, stacked
                        -- inside each other with no gap and no slots, so ONE
                        -- knife swing touches and kills every one of them
                        for _,vc in ipairs(victims) do
                                pcall(freezeInFront,vc,myRoot,forward)
                        end
                        if tool.Parent~=player.Character then
                                local myHum=player.Character and player.Character:FindFirstChildOfClass("Humanoid")
                                if myHum then pcall(function() myHum:EquipTool(tool) end) end
                        end
                        -- synthetic knife touch on EVERY victim + ONE aim &
                        -- click: they all stand on the same point
                        for _,vc in ipairs(victims) do pcall(touchKill,vc) end
                        pcall(clickKill,victims[1],tool)
                        task.wait(0.4)
                end
                -- release everyone we froze
                for _,p in ipairs(Players:GetPlayers()) do
                        if p~=player and p.Character then
                                local r=p.Character:FindFirstChild("HumanoidRootPart")
                                if r then pcall(function() r.Anchored=false end) end
                        end
                end
        end)
        killSequenceBusy=false
end
makeAction(pages.Murderer,314,180,200,"Kill All",doKillAll)
local autoKillAllEnabled=false
makeToggle(pages.Murderer,314,232,200,"Auto Kill All",function(v) autoKillAllEnabled=v end)

-- ═══════ SHERIFF ═══════
local aimbotEnabled=false
local aimbotHotkey=nil
local hotkeyListening=false
local function getMurderer()
	for _,p in ipairs(Players:GetPlayers()) do
		if p~=player and p.Character then
			local hum=p.Character:FindFirstChildOfClass("Humanoid")
			if hum and hum.Health>0 and roleOf(p)=="Murderer" then return p end
		end
	end
	return nil
end
local AIM_PARTS={"UpperTorso","Torso","LowerTorso","HumanoidRootPart","Head"}
local function firstVisiblePart(char)
        local cam=workspace.CurrentCamera
        if not cam or not char then return nil end
        local rp=RaycastParams.new()
        rp.FilterType=Enum.RaycastFilterType.Exclude
        rp.FilterDescendantsInstances={player.Character}
        local origin=cam.CFrame.Position
        for _,name in ipairs(AIM_PARTS) do
                local part=char:FindFirstChild(name)
                if part then
                        local res=workspace:Raycast(origin,part.Position-origin,rp)
                        -- visible = nothing blocks the ray, or the blocker is the
                        -- target's own body (an arm in front of the torso still kills)
                        if not res or (res.Instance and res.Instance:IsDescendantOf(char)) then
                                return part
                        end
                end
        end
        return nil
end
local function aimAtTarget(target,instant)
        if not target or not target.Character then return false end
        local cam=workspace.CurrentCamera
        if not cam then return false end
        -- PREFER THE TORSO, not the head: pick the first part of the priority
        -- list that is actually visible on screen (torse ou partie visible)
        local part=firstVisiblePart(target.Character)
        if not part then
                for _,name in ipairs(AIM_PARTS) do
                        part=target.Character:FindFirstChild(name)
                        if part then break end
                end
        end
        if not part then return false end
        local aimPos=part.Position
        local root=target.Character:FindFirstChild("HumanoidRootPart")
        if root then
                local vel=root.AssemblyLinearVelocity
                local dist=(aimPos-cam.CFrame.Position).Magnitude
                local predTime=dist/1500
                aimPos=aimPos+vel*predTime
        end
        local camPos=cam.CFrame.Position
        local desired=CFrame.lookAt(camPos,aimPos)
        if instant then cam.CFrame=desired
        else cam.CFrame=cam.CFrame:Lerp(desired,0.6) end
        return true
end
local function doAimbotTick()
	if not aimbotEnabled then return end
	-- ROLE GATE: the aimbot is a sheriff / hero tool, usable in the round only
	if not amInRound() or not hasGun() then return end
	local murderer=getMurderer()
	if murderer then aimAtTarget(murderer,false) end
end
local function doKillMurderer()
	if killSequenceBusy then return end
	killSequenceBusy=true
	pcall(function()
		-- ROLE GATE: only the sheriff / hero (Gun holder) can kill the
		-- murderer, and only while actually in the round
		if not amInRound() or not hasGun() then return end
		local murderer=getMurderer()
		if not murderer or not murderer.Character then return end
		local myChar=player.Character
		if not myChar then return end
		local myRoot=myChar:FindFirstChild("HumanoidRootPart")
		if not myRoot then return end
		local victimChar=murderer.Character
		local hum=victimChar:FindFirstChildOfClass("Humanoid")
		if not hum or hum.Health<=0 then return end
		-- ONE single sequence: the murderer is frozen in front of us and
		-- shot. killOne() stops the moment the murderer is dead.
		local tool=equipGun()
		if not tool then tool=player.Character and player.Character:FindFirstChild("Gun") end
		local forward=flatForward()
		pcall(killOne,victimChar,myRoot,forward,tool)
	end)
	killSequenceBusy=false
end
local function isToolEquipped(tool)
	local parent=tool.Parent
	while parent do
		if parent:IsA("Model") and Players:GetPlayerFromCharacter(parent) then return true end
		if parent:IsA("Player") then return true end
		if parent:IsA("Backpack") then return true end
		parent=parent.Parent
	end
	return false
end
local function findDroppedGun()
	-- MM2 spawns a "GunDrop" part/model in workspace when the sheriff dies;
	-- other games drop the Gun Tool itself. Handle both.
	local drop=workspace:FindFirstChild("GunDrop",true)
	if drop then return drop end
	for _,d in ipairs(workspace:GetDescendants()) do
		if d:IsA("Tool") and d.Name=="Gun" and d:FindFirstChild("Handle") and not isToolEquipped(d) then
			return d
		end
	end
	for _,d in ipairs(workspace:GetChildren()) do
		if (d:IsA("Model") or d:IsA("BasePart")) and d.Name:lower():find("gun") and not Players:GetPlayerFromCharacter(d) then
			return d
		end
	end
	return nil
end
local function gunDropPart(drop)
	if drop:IsA("BasePart") then return drop end
	if drop:IsA("Model") then
		return drop.PrimaryPart or drop:FindFirstChildWhichIsA("BasePart",true)
	end
	if drop:IsA("Tool") then
		return drop:FindFirstChild("Handle")
	end
	return nil
end
local grabBusy=false
local function grabGun()
        if grabBusy then return end
        local char=player.Character
        if not char then return end
        local hrp=char:FindFirstChild("HumanoidRootPart")
        if not hrp then return end
        if hasGun() then return end
        local drop=findDroppedGun()
        if not drop then return end
        local part=gunDropPart(drop)
        if not part then return end
        grabBusy=true
        local originalCFrame=hrp.CFrame
        for _=1,3 do
                if not (hrp.Parent and part.Parent) then break end
                -- stand ON the drop so the game's own Touched handler fires
                hrp.CFrame=part.CFrame+Vector3.new(0,2.5,0)
                task.wait(0.15)
                if firetouchinterestFn then
                        pcall(firetouchinterestFn,hrp,part,1)
                        pcall(firetouchinterestFn,hrp,part,0)
                        for _,bp in ipairs(char:GetDescendants()) do
                                if bp:IsA("BasePart") then
                                        pcall(firetouchinterestFn,bp,part,1)
                                        pcall(firetouchinterestFn,bp,part,0)
                                end
                        end
                end
                task.wait(0.15)
                if hasGun() then break end
                if not drop.Parent then break end
        end
        -- TP BACK THAT STICKS: re-assert the saved position over several
        -- frames and zero the velocity, so walking / flying / another loop
        -- can never drag us away while the teleport settles
        for _=1,4 do
                if hrp.Parent then
                        pcall(function()
                                hrp.AssemblyLinearVelocity=Vector3.zero
                                hrp.AssemblyAngularVelocity=Vector3.zero
                                hrp.CFrame=originalCFrame
                        end)
                end
                RunService.RenderStepped:Wait()
        end
        if hrp.Parent then
                pcall(function()
                        hrp.AssemblyLinearVelocity=Vector3.zero
                        hrp.CFrame=originalCFrame
                end)
        end
        grabBusy=false
end
local aimRow=button(pages.Sheriff,314,180,150,44,C.btn,9)
local aimLabel=label(aimRow,14,0,80,44,"Aimbot",20,C.grey,FONT.Medium)
aimLabel.Active=false
local aimState=label(aimRow,94,0,40,44,"OFF",18,C.dim,FONT.Bold)
aimState.TextXAlignment=Enum.TextXAlignment.Right
aimState.Active=false
connect(aimRow.Activated,function()
	aimbotEnabled=not aimbotEnabled
	aimState.Text=aimbotEnabled and "ON" or "OFF"
	aimState.TextColor3=aimbotEnabled and C.white or C.dim
end)
local hkBtn=button(pages.Sheriff,468,180,46,44,C.selected,9)
local hkText=label(hkBtn,0,0,46,44,"HK",15,C.white,FONT.Medium)
hkText.TextXAlignment=Enum.TextXAlignment.Center
connect(hkBtn.Activated,function()
	hotkeyListening=true
	hkText.Text="..."
end)
connect(UserInputService.InputBegan,function(input,gameProcessed)
	if gameProcessed then return end
	if input.UserInputType~=Enum.UserInputType.Keyboard then return end
	local keyCode=input.KeyCode
	if hotkeyListening then
		if keyCode==Enum.KeyCode.Delete or keyCode==Enum.KeyCode.Backspace then
			aimbotHotkey=nil
			hkText.Text="HK"
		else
			aimbotHotkey=keyCode
			hkText.Text=keyCode.Name:sub(1,3)
		end
		hotkeyListening=false
		return
	end
	if keyCode==Enum.KeyCode.Delete and aimbotHotkey then
		aimbotHotkey=nil
		hkText.Text="HK"
		return
	end
	if aimbotHotkey and keyCode==aimbotHotkey then
		aimbotEnabled=not aimbotEnabled
		aimState.Text=aimbotEnabled and "ON" or "OFF"
		aimState.TextColor3=aimbotEnabled and C.white or C.dim
	end
end)
registerSetting("Aimbot",function() return aimbotEnabled end,function(v)
	aimbotEnabled=v==true
	aimState.Text=aimbotEnabled and "ON" or "OFF"
	aimState.TextColor3=aimbotEnabled and C.white or C.dim
end,false)
registerSetting("Aimbot Key",function() return aimbotHotkey and aimbotHotkey.Name or "" end,function(v)
	local kc=nil
	if v and v~="" then pcall(function() kc=Enum.KeyCode[tostring(v)] end) end
	aimbotHotkey=kc
	hkText.Text=kc and kc.Name:sub(1,3) or "HK"
end,"")
makeAction(pages.Sheriff,314,232,200,"Kill Murderer",doKillMurderer)
makeAction(pages.Sheriff,314,284,200,"Grab Gun",grabGun)
local autoGrabGunEnabled=false
makeToggle(pages.Sheriff,314,336,200,"Auto Grab Gun",function(v) autoGrabGunEnabled=v end)
connect(workspace.DescendantAdded,function(d)
	if not autoGrabGunEnabled then return end
	if d.Name=="GunDrop" or (d:IsA("Tool") and d.Name=="Gun") then
		task.spawn(function()
			task.wait(0.15)
			if alive and autoGrabGunEnabled and amInRound() and not hasGun() then
				pcall(grabGun)
			end
		end)
	end
end)

-- ═══════ AUTO SHOOT MURDERER ═══════
-- When enabled: as soon as the murderer is alive and we hold the Gun,
-- aim at him and fire. The shot is FORCED onto the murderer by the
-- ShootGun retarget hook, so it always arrives even if the cursor was
-- not exactly on him.
local autoShootEnabled=false
local lastAutoShoot=0
local function doAutoShootTick()
	if not autoShootEnabled then return end
	if not amInRound() or not hasGun() then return end
	local m=getMurderer()
	if not (m and m.Character) then return end
	local hum=m.Character:FindFirstChildOfClass("Humanoid")
	if not hum or hum.Health<=0 then return end
	if os.clock()-lastAutoShoot<0.9 then return end
	lastAutoShoot=os.clock()
	pcall(aimAtTarget,m,true)
	task.spawn(function()
		local tool=player.Character and player.Character:FindFirstChild("Gun")
		if not tool then tool=equipGun() end
		pcall(fireGunAt,m.Character,tool)
	end)
end
makeToggle(pages.Sheriff,314,388,200,"Auto Shoot Murderer",function(v) autoShootEnabled=v end)

-- ═══════ PLAYER ═══════
local playerPage=pages.Player
label(playerPage,314,140,200,24,"MOVEMENT",20,C.white,FONT.Bold)
label(playerPage,560,140,200,24,"TP / FOLLOW",20,C.white,FONT.Bold)
label(playerPage,800,140,200,24,"FLING",20,C.white,FONT.Bold)
for _,x in ipairs({545,785}) do frame(playerPage,x,150,2,H-180,C.line) end

local noClipEnabled=false
local infiniteJumpEnabled=false
local followTarget=nil
local followEnabled=false
local autoFlingEnabled=false
local flingAuraEnabled=false
local flingTarget=nil
local tpTarget=nil
local savedSpeed=16


makeToggle(playerPage,314,172,200,"No Clip",function(v)
	noClipEnabled=v
	if not v and player.Character then
		for _,d in ipairs(player.Character:GetDescendants()) do
			if d:IsA("BasePart") then d.CanCollide=true end
		end
	end
	if v and player.Character then
		for _,d in ipairs(player.Character:GetDescendants()) do
			if d:IsA("BasePart") then d.CanCollide=false end
		end
	end
end)
local speedSlider=makeSlider(playerPage,314,224,200,1,150,16,"Speed Walk",function(v)
	savedSpeed=v
	if player.Character then
		local hum=player.Character:FindFirstChildOfClass("Humanoid")
		if hum then hum.WalkSpeed=v end
	end
end)
makeToggle(playerPage,314,284,200,"Infinite Jump",function(v) infiniteJumpEnabled=v end)
makeSlider(playerPage,314,336,200,1,600,196,"Gravity",function(v) workspace.Gravity=v end)

local flyEnabled=false
local flySpeed=60
local FLY_V,FLY_G="HermureFlyV","HermureFlyG"
local function flyCleanup()
        local char=player.Character
        if char then
                local root=char:FindFirstChild("HumanoidRootPart")
                if root then
                        for _,n in ipairs({FLY_V,FLY_G}) do
                                local d=root:FindFirstChild(n)
                                if d then pcall(function() d:Destroy() end) end
                        end
                end
                local hum=char:FindFirstChildOfClass("Humanoid")
                if hum then
                        pcall(function() hum:ChangeState(Enum.HumanoidStateType.GettingUp) end)
                end
        end
end
makeToggle(playerPage,314,392,200,"Fly",function(v)
        flyEnabled=v
        if not v then pcall(flyCleanup) end
end)
makeSlider(playerPage,314,444,200,1,150,60,"Fly Speed",function(v) flySpeed=v end)


local function makeDropdown(parent,x,y,w,onSelect)
	local btn=button(parent,x,y,w,40,C.btn,9)
	local txt=label(btn,12,0,w-40,40,"Select...",18,C.grey,FONT.Regular)
	local arrow=label(btn,w-30,0,30,40,"▼",16,C.grey,FONT.Bold)
	arrow.TextXAlignment=Enum.TextXAlignment.Center
	local listFrame=new("ScrollingFrame",{
		Position=UDim2.fromOffset(x,y+42),
		Size=UDim2.fromOffset(w,150),
		BackgroundColor3=C.content,
		BorderSizePixel=0,
		ScrollBarThickness=4,
		CanvasSize=UDim2.new(0,0,0,0),
		AutomaticCanvasSize=Enum.AutomaticSize.Y,
		Visible=false,
		ZIndex=50,
		ClipsDescendants=true
	},parent)
	corner(listFrame,9)
	new("UIListLayout",{Padding=UDim.new(0,2)},listFrame)
	new("UIPadding",{PaddingTop=UDim.new(0,4),PaddingLeft=UDim.new(0,4),PaddingRight=UDim.new(0,4),PaddingBottom=UDim.new(0,4)},listFrame)
	local selected=nil
	local function refresh()
		for _,child in ipairs(listFrame:GetChildren()) do
			if child:IsA("TextButton") then child:Destroy() end
		end
		for _,p in ipairs(Players:GetPlayers()) do
			if p~=player then
				local item=new("TextButton",{Size=UDim2.new(1,0,0,32),BackgroundColor3=C.btn,BorderSizePixel=0,AutoButtonColor=false,Text="",ZIndex=51},listFrame)
				corner(item,6)
				local it=label(item,8,0,w-20,32,p.Name,16,C.grey,FONT.Regular)
				it.ZIndex=52
				connect(item.Activated,function()
					selected=p
					txt.Text=p.Name
					txt.TextColor3=C.white
					listFrame.Visible=false
					if onSelect then onSelect(p) end
				end)
			end
		end
	end
	connect(btn.Activated,function()
		listFrame.Visible=not listFrame.Visible
		if listFrame.Visible then refresh() end
	end)
	local handle={button=btn,listFrame=listFrame,getSelected=function() return selected end}
	table.insert(allDropdowns,handle)
	return handle
end

label(playerPage,560,172,200,22,"TP to Player",17,C.soft,FONT.Medium)
local tpDropdown=makeDropdown(playerPage,560,196,200,function(p) tpTarget=p end)
makeAction(playerPage,560,242,200,"Teleport",function()
	if tpTarget and tpTarget.Character and player.Character then
		local myRoot=player.Character:FindFirstChild("HumanoidRootPart")
		local targetRoot=tpTarget.Character:FindFirstChild("HumanoidRootPart")
		if myRoot and targetRoot then myRoot.CFrame=targetRoot.CFrame*CFrame.new(0,0,3) end
	end
end)
label(playerPage,560,300,200,22,"Follow Player",17,C.soft,FONT.Medium)
local followDropdown=makeDropdown(playerPage,560,324,200,function(p) followTarget=p end)
makeToggle(playerPage,560,370,200,"Follow",function(v) followEnabled=v end)

label(playerPage,800,172,200,22,"Fling Player",17,C.soft,FONT.Medium)
local flingDropdown=makeDropdown(playerPage,800,196,200,function(p) flingTarget=p end)
local flingBusy=false
-- ============================================================
-- FLING (anchored self + fixed spot + replicated velocity)
-- Our root is anchored for the burst: NOTHING can apply an impulse to us,
-- so we never move. We place our root at ONE fixed spot inside the victim
-- (no teleporting around, no spinning) and set an insane replicated
-- velocity every physics step: the victim's client resolves that contact
-- and ejects their whole body into the air at full force.
-- ============================================================
local function pumpFling(targetChar,duration)
	if flingBusy or not targetChar then return end
	if targetChar==player.Character then return end
	local myChar=player.Character
	local myRoot=myChar and myChar:FindFirstChild("HumanoidRootPart")
	if not myRoot then return end
	if not targetChar:FindFirstChild("HumanoidRootPart") then return end
	flingBusy=true
	task.spawn(function()
		local savedCFrame=myRoot.CFrame
		myRoot.Anchored=true
		local start=os.clock()
		while alive and os.clock()-start<(duration or 0.9) do
			RunService.Stepped:Wait()
			if not myRoot.Parent then break end
			local tRoot=targetChar and targetChar.Parent and targetChar:FindFirstChild("HumanoidRootPart")
			if not tRoot then break end
			myRoot.CFrame=tRoot.CFrame*CFrame.new(0,-0.8,0)
			myRoot.AssemblyLinearVelocity=Vector3.new(math.random(-99999,99999),9999999,math.random(-99999,99999))
			myRoot.AssemblyAngularVelocity=Vector3.new(9999999,9999999,9999999)
		end
		if myRoot.Parent then
			myRoot.CFrame=savedCFrame
			myRoot.AssemblyLinearVelocity=Vector3.zero
			myRoot.AssemblyAngularVelocity=Vector3.zero
			myRoot.Anchored=false
		end
		local myHum=myChar and myChar:FindFirstChildOfClass("Humanoid")
		if myHum then pcall(function() myHum:ChangeState(Enum.HumanoidStateType.GettingUp) end) end
		flingBusy=false
	end)
end
local function flingChar(targetChar)
	pumpFling(targetChar,0.9)
end
local function touchLaunch(targetChar)
	pumpFling(targetChar,1.2)
end

makeAction(playerPage,800,242,200,"Fling",function()
	if flingTarget and flingTarget.Character then pcall(flingChar,flingTarget.Character) end
end)
makeToggle(playerPage,800,296,200,"Auto Fling",function(v) autoFlingEnabled=v end)
makeToggle(playerPage,800,348,200,"Fling Aura",function(v) flingAuraEnabled=v end)

-- ═══════ BIGGEST HITBOX ═══════
-- Enlarges the HumanoidRootPart of every other player (x1 = base size,
-- x4 = four times bigger), so knife touches and shots connect far more
-- easily. Turning it off (or sliding back to x1) restores the real size.
local hitboxEnabled=false
local hitboxMult=1
local hitboxSaved={}
local function hitboxRestoreAll()
	for part,size in pairs(hitboxSaved) do
		if part.Parent then pcall(function() part.Size=size end) end
	end
	hitboxSaved={}
end
local function hitboxApply()
	local mult=hitboxEnabled and hitboxMult or 1
	for _,p in ipairs(Players:GetPlayers()) do
		if p~=player then
			local c=p.Character
			local root=c and c:FindFirstChild("HumanoidRootPart")
			if root then
				if hitboxSaved[root]==nil then
					local s=root.Size
					hitboxSaved[root]=s
				end
				if mult<=1 then
					pcall(function() root.Size=hitboxSaved[root] end)
				else
					pcall(function()
						root.Size=hitboxSaved[root]*mult
						root.CanCollide=false
						root.Massless=true
					end)
				end
			end
		end
	end
end
makeToggle(playerPage,800,408,200,"Biggest Hitbox",function(v)
	hitboxEnabled=v
	if not v then hitboxRestoreAll() else pcall(hitboxApply) end
end)
makeSlider(playerPage,800,460,200,1,4,1,"Hitbox Size",function(v)
	hitboxMult=v
	if hitboxEnabled then pcall(hitboxApply) else hitboxRestoreAll() end
end)
task.spawn(function()
	while alive do
		task.wait(0.25)
		if not alive then break end
		for part in pairs(hitboxSaved) do
			if not part.Parent then hitboxSaved[part]=nil end
		end
		if hitboxEnabled and hitboxMult>1 then pcall(hitboxApply) end
	end
end)

-- ═══════ AUTOFARM ═══════
-- Auto Collect Coin: we fly noclip BELOW the map (2 studs under the
-- floor, lying horizontal, torso facing up), go from coin to coin, and
-- once we are exactly under a coin we rise up onto it to collect it.
-- Auto Kill All: same job as the Murderer "Auto Kill All", but we first
-- hide in a safe spot (10 studs under the lowest floor you can stand on
-- in game), then tp in front of each player, exactly where he looks,
-- and hit without aiming. As sheriff / hero the same mechanism is used
-- to kill the murderer with the Gun.
-- Options: Wait Full Bag (only start killing once the coin bag is
-- full), Auto Grab Gun (INSTANT grab of a dropped gun, then tp back to
-- the farming spot), Kill At End (once the bag is full: kill the
-- murderer with the gun, or the sheriff with the knife).
local afPage=pages.Autofarm
label(afPage,314,140,200,24,"FARM",20,C.white,FONT.Bold)
label(afPage,560,140,200,24,"KILL",20,C.white,FONT.Bold)
label(afPage,800,140,200,24,"OPTIONS",20,C.white,FONT.Bold)
for _,x in ipairs({545,785}) do frame(afPage,x,150,2,H-180,C.line) end

local afCollectEnabled=false
local afKillAllEnabled=false
local afKillAtEnd=false
local afWaitFullBag=false
local afGrabGunEnabled=false
local afEndDone=false
local afNeedCollideRestore=false

local afState={coins={},coin=nil,phase="Idle",hoverY=nil,heading=Vector3.new(0,0,-1),blacklist={},tries={},lastScan=0,collectT0=0}
local function afResetRound()
	afState.coins={}
	afState.coin=nil
	afState.blacklist={}
	afState.tries={}
	afState.hoverY=nil
	afState.phase="Idle"
	afEndDone=false
end

local function scanCoins()
	local out={}
	for _,d in ipairs(workspace:GetDescendants()) do
		if d:IsA("BasePart") and d.Parent and d.Transparency<1 then
			local n=d.Name:lower()
			if n:find("coin") then out[#out+1]=d end
		end
	end
	return out
end

local function groundYUnder(pos,extraExclude)
	local params=RaycastParams.new()
	params.FilterType=Enum.RaycastFilterType.Exclude
	local excl={}
	for _,p in ipairs(Players:GetPlayers()) do
		if p.Character then excl[#excl+1]=p.Character end
	end
	if extraExclude then
		for _,e in ipairs(extraExclude) do excl[#excl+1]=e end
	end
	params.FilterDescendantsInstances=excl
	local ok,res=pcall(function()
		return workspace:Raycast(pos+Vector3.new(0,3,0),Vector3.new(0,-600,0),params)
	end)
	if ok and res then return res.Position.Y end
	return nil
end

local function lowestStandableY()
	local best=nil
	local probes={}
	local myRoot=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	if myRoot then probes[#probes+1]=myRoot.Position end
	for _,p in ipairs(Players:GetPlayers()) do
		if p~=player then
			local r=p.Character and p.Character:FindFirstChild("HumanoidRootPart")
			if r then probes[#probes+1]=r.Position end
		end
	end
	for _,c in ipairs(afState.coins) do probes[#probes+1]=c.Position end
	for _,pos in ipairs(probes) do
		local y=groundYUnder(pos)
		if y and (not best or y<best) then best=y end
	end
	return best
end

-- coin bag: read the n/m counter in the MM2 HUD when it exists
local bagCacheT=0
local bagCur,bagMax=nil,nil
local function bagStatus()
	local now=os.clock()
	if now-bagCacheT>1 then
		bagCacheT=now
		bagCur,bagMax=nil,nil
		local mg=playerGui:FindFirstChild("MainGUI")
		if mg then
			for _,d in ipairs(mg:GetDescendants()) do
				if d:IsA("TextLabel") then
					local a,b=d.Text:match("(%d+)%s*/%s*(%d+)")
					if a and b then
						local anc=d.Parent
						local hit=false
						for _=1,3 do
							if not anc then break end
							local an=anc.Name:lower()
							if an:find("coin") or an:find("bag") or an:find("money") then hit=true break end
							anc=anc.Parent
						end
						if hit then bagCur,bagMax=tonumber(a),tonumber(b) break end
					end
				end
			end
		end
	end
	return bagCur,bagMax
end
local function isBagFull()
	local cur,mx=bagStatus()
	if cur and mx and mx>0 then return cur>=mx end
	-- no bag counter on this HUD: consider full when nothing collectible remains
	local any=false
	for _,c in ipairs(afState.coins) do
		if c.Parent and c.Transparency<1 and not afState.blacklist[c] then any=true break end
	end
	return not any
end

local function farmPickCoin(root)
	local best,bestD=nil,nil
	for _,c in ipairs(afState.coins) do
		if c.Parent and c.Transparency<1 and not afState.blacklist[c] then
			local d=(Vector3.new(c.Position.X,root.Position.Y,c.Position.Z)-root.Position).Magnitude
			if not bestD or d<bestD then best,bestD=c,d end
		end
	end
	return best
end

local function farmPose(cf)
	local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	if root then
		pcall(function()
			root.AssemblyLinearVelocity=Vector3.zero
			root.AssemblyAngularVelocity=Vector3.zero
			root.CFrame=cf
		end)
	end
end
local function faceUp(pos,heading)
	return CFrame.lookAt(pos,pos+heading)*CFrame.Angles(math.rad(90),0,0)
end

local function farmMovementStep(dt)
	local char=player.Character
	local root=char and char:FindFirstChild("HumanoidRootPart")
	local hum=char and char:FindFirstChildOfClass("Humanoid")
	if not (root and hum and hum.Health>0) then return end
	pcall(function() hum.PlatformStand=true end)
	local now=os.clock()
	if now-afState.lastScan>1 then
		afState.lastScan=now
		afState.coins=scanCoins()
	end
	if afState.coin and (not afState.coin.Parent or afState.coin.Transparency>=1) then
		afState.coin=nil
		afState.hoverY=nil
	end
	if not afState.coin then
		afState.coin=farmPickCoin(root)
		afState.hoverY=nil
		if not afState.coin then
			afState.phase="No coin"
			farmPose(faceUp(root.Position,afState.heading))
			return
		end
	end
	local coin=afState.coin
	local pos=root.Position
	if not afState.hoverY then
		local g=groundYUnder(coin.Position,{coin})
		local h=(g or (coin.Position.Y-6))-2
		if h>coin.Position.Y-2 then h=coin.Position.Y-2 end
		afState.hoverY=h
	end
	if afState.phase=="Idle" or afState.phase=="No coin" then afState.phase="Travel" end
	if afState.phase=="Travel" then
		-- below the map, 2 studs under the floor, from coin to coin
		local target=Vector3.new(coin.Position.X,afState.hoverY,coin.Position.Z)
		local flat=Vector3.new(target.X-pos.X,0,target.Z-pos.Z)
		if flat.Magnitude>0.9 then
			local dir=flat.Unit
			afState.heading=dir
			local step=math.min(flat.Magnitude,math.max(90*dt,0.5))
			local np=Vector3.new(pos.X+dir.X*step,afState.hoverY,pos.Z+dir.Z*step)
			farmPose(faceUp(np,dir))
		else
			afState.phase="Rise"
		end
	elseif afState.phase=="Rise" then
		-- we are exactly below the coin: rise up onto it
		local np=Vector3.new(coin.Position.X,pos.Y+math.max(60*dt,0.4),coin.Position.Z)
		if np.Y>=coin.Position.Y-0.5 then
			farmPose(CFrame.new(coin.Position)*CFrame.Angles(math.rad(90),0,0))
			if firetouchinterestFn then
				pcall(firetouchinterestFn,root,coin,1)
				pcall(firetouchinterestFn,root,coin,0)
				for _,bp in ipairs(char:GetDescendants()) do
					if bp:IsA("BasePart") then
						pcall(firetouchinterestFn,bp,coin,1)
						pcall(firetouchinterestFn,bp,coin,0)
					end
				end
			end
			afState.phase="Collect"
			afState.collectT0=os.clock()
		else
			farmPose(faceUp(np,afState.heading))
		end
	elseif afState.phase=="Collect" then
		farmPose(CFrame.new(coin.Position)*CFrame.Angles(math.rad(90),0,0))
		if os.clock()-afState.collectT0>0.3 then
			if coin.Parent and coin.Transparency<1 then
				afState.tries[coin]=(afState.tries[coin] or 0)+1
				if afState.tries[coin]>=3 then afState.blacklist[coin]=true end
			end
			afState.coin=nil
			afState.hoverY=nil
			afState.phase="Travel"
		end
	end
end

-- INSTANT gun grab: tp on the drop, fire the touch, tp straight back to
-- the farming position and resume the farm. No long waits.
local function farmGrabGun()
	if grabBusy then return end
	local char=player.Character
	local hrp=char and char:FindFirstChild("HumanoidRootPart")
	if not hrp or hasGun() then return end
	local drop=findDroppedGun()
	if not drop then return end
	local part=gunDropPart(drop)
	if not part then return end
	grabBusy=true
	local savedCF=hrp.CFrame
	pcall(function()
		hrp.AssemblyLinearVelocity=Vector3.zero
		hrp.CFrame=part.CFrame+Vector3.new(0,1.5,0)
	end)
	task.wait(0.05)
	if firetouchinterestFn then
		pcall(firetouchinterestFn,hrp,part,1)
		pcall(firetouchinterestFn,hrp,part,0)
		for _,bp in ipairs(char:GetDescendants()) do
			if bp:IsA("BasePart") then
				pcall(firetouchinterestFn,bp,part,1)
				pcall(firetouchinterestFn,bp,part,0)
			end
		end
	end
	task.wait(0.06)
	if not hasGun() and part.Parent then
		pcall(function() hrp.CFrame=part.CFrame+Vector3.new(0,1.5,0) end)
		pcall(firetouchinterestFn,hrp,part,1)
		pcall(firetouchinterestFn,hrp,part,0)
		task.wait(0.08)
	end
	for _=1,4 do
		if hrp.Parent then
			pcall(function()
				hrp.AssemblyLinearVelocity=Vector3.zero
				hrp.CFrame=savedCF
			end)
		end
		RunService.RenderStepped:Wait()
	end
	grabBusy=false
end

-- the farm kill phase: safe spot first, then tp in front of each player,
-- exactly where he looks, and hit without aiming
local function doFarmKillAll()
	if killSequenceBusy then return end
	killSequenceBusy=true
	task.spawn(function()
		pcall(function()
			local myChar=player.Character
			local myRoot=myChar and myChar:FindFirstChild("HumanoidRootPart")
			if not (myChar and myRoot and amInRound()) then return end
			local amMurderer=hasKnife()
			local amGun=hasGun()
			if not amMurderer and not amGun then return end
			local savedCF=myRoot.CFrame
			-- safe spot: 10 studs under the lowest floor we could stand on
			local lowY=lowestStandableY() or (myRoot.Position.Y-10)
			pcall(function()
				myRoot.AssemblyLinearVelocity=Vector3.zero
				myRoot.CFrame=CFrame.new(Vector3.new(myRoot.Position.X,lowY-10,myRoot.Position.Z))
			end)
			task.wait(0.15)
			local deadline=os.clock()+90
			while alive and os.clock()<deadline and amInRound() do
				local targets={}
				if amMurderer then
					for _,p in ipairs(Players:GetPlayers()) do
						if p~=player and isInRound(p) then table.insert(targets,p) end
					end
				else
					local m=getMurderer()
					if m and isInRound(m) then targets={m} end
				end
				local anyAlive=false
				for _,p in ipairs(targets) do
					local vc=p.Character
					local hum=vc and vc:FindFirstChildOfClass("Humanoid")
					if vc and hum and hum.Health>0 and vc:FindFirstChild("HumanoidRootPart") then
						anyAlive=true
						local vr=vc:FindFirstChild("HumanoidRootPart")
						-- tp in front of the player, where he looks
						local look=vr.CFrame.LookVector
						local flatLook=Vector3.new(look.X,0,look.Z)
						flatLook=(flatLook.Magnitude>0.05) and flatLook.Unit or Vector3.new(0,0,-1)
						local spot=vr.Position+flatLook*3.4
						pcall(function()
							myRoot.AssemblyLinearVelocity=Vector3.zero
							myRoot.CFrame=CFrame.lookAt(spot,vr.Position)
						end)
						-- hit without aiming
						local tool=nil
						local t0=os.clock()
						while alive and os.clock()-t0<2.5 and hum.Parent and hum.Health>0 do
							if not (tool and tool.Parent==player.Character) then
								if amMurderer then equipKnife() else equipGun() end
								task.wait(0.05)
								tool=player.Character and player.Character:FindFirstChild(amMurderer and "Knife" or "Gun")
							end
							if amMurderer then
								pcall(touchKill,vc,tool)
								pcall(clickKill,vc,tool)
							else
								pcall(fireGunAt,vc,tool)
							end
							task.wait(0.3)
						end
					end
				end
				if not anyAlive then break end
				task.wait(0.2)
			end
			-- back to the farming position
			if myRoot.Parent then
				for _=1,3 do
					if not myRoot.Parent then break end
					pcall(function()
						myRoot.AssemblyLinearVelocity=Vector3.zero
						myRoot.CFrame=savedCF
					end)
					RunService.RenderStepped:Wait()
				end
			end
		end)
		killSequenceBusy=false
	end)
end

-- end of the farm: optional final kill (murderer with the gun / sheriff
-- with the knife)
local function doFarmEndKill()
	local myChar=player.Character
	local myRoot=myChar and myChar:FindFirstChild("HumanoidRootPart")
	if not (myChar and myRoot) then return end
	if hasGun() then
		local m=getMurderer()
		if m and m.Character then
			local hum=m.Character:FindFirstChildOfClass("Humanoid")
			if hum and hum.Health>0 then
				local tool=equipGun()
				pcall(killOne,m.Character,myRoot,flatForward(),tool)
			end
		end
	elseif hasKnife() then
		for _,p in ipairs(Players:GetPlayers()) do
			if p~=player and isInRound(p) and roleOf(p)=="Sheriff" then
				local hum=p.Character and p.Character:FindFirstChildOfClass("Humanoid")
				if hum and hum.Health>0 then
					equipKnife()
					local tool=player.Character:FindFirstChild("Knife")
					pcall(killOne,p.Character,myRoot,flatForward(),tool)
				end
				break
			end
		end
	end
end

local farmStatusLabel=label(afPage,314,224,200,150,"Idle",16,C.dim,FONT.Regular)
farmStatusLabel.TextWrapped=true
local killStatusLabel=label(afPage,560,276,200,120,"Idle",16,C.dim,FONT.Regular)
killStatusLabel.TextWrapped=true

makeToggle(afPage,314,172,200,"Auto Collect Coin",function(v)
	afCollectEnabled=v
	if not v then
		afState.phase="Idle"
		afState.coin=nil
		local char=player.Character
		local hum=char and char:FindFirstChildOfClass("Humanoid")
		if hum then pcall(function() hum.PlatformStand=false end) end
		if not noClipEnabled and char then
			for _,d in ipairs(char:GetDescendants()) do
				if d:IsA("BasePart") then d.CanCollide=true end
			end
		end
	end
end,"Farm Auto Collect Coin")
makeToggle(afPage,560,172,200,"Auto Kill All",function(v) afKillAllEnabled=v end,"Farm Auto Kill All")
makeToggle(afPage,560,224,200,"Kill At End",function(v) afKillAtEnd=v end,"Farm Kill At End")
makeToggle(afPage,800,172,200,"Wait Full Bag",function(v) afWaitFullBag=v end,"Farm Wait Full Bag")
makeToggle(afPage,800,224,200,"Auto Grab Gun",function(v) afGrabGunEnabled=v end,"Farm Auto Grab Gun")

-- live status display
task.spawn(function()
	while alive do
		task.wait(0.5)
		if not alive then break end
		pcall(function()
			local cur,mx=bagStatus()
			local n=0
			for _,c in ipairs(afState.coins) do
				if c.Parent and c.Transparency<1 and not afState.blacklist[c] then n=n+1 end
			end
			local bagTxt=cur and (cur.."/"..mx) or "?"
			farmStatusLabel.Text="State: "..afState.phase.."\nCoins left: "..n.."\nBag: "..bagTxt
			local ktxt="Idle"
			if killSequenceBusy then
				ktxt="Kill sequence running..."
			elseif afKillAllEnabled then
				if afWaitFullBag and not isBagFull() then
					ktxt="Waiting full bag..."
				else
					ktxt="Armed (kills in round)"
				end
			elseif afKillAtEnd then
				ktxt="Kill at end of farm"
			end
			killStatusLabel.Text=ktxt
		end)
	end
end)

-- the farm worker: movement, kill trigger, instant gun grab, end kill
task.spawn(function()
	while alive do
		local dt=RunService.Heartbeat:Wait()
		if not alive then break end
		local ok,err=pcall(function()
			local char=player.Character
			local root=char and char:FindFirstChild("HumanoidRootPart")
			local hum=char and char:FindFirstChildOfClass("Humanoid")
			if not (root and hum and hum.Health>0) then return end
			local inRound=amInRound()
			if not inRound then
				afResetRound()
				return
			end
			local farmAny=afCollectEnabled or afKillAllEnabled or afKillAtEnd or afGrabGunEnabled
			if farmAny then
				afNeedCollideRestore=true
				for _,d in ipairs(char:GetDescendants()) do
					if d:IsA("BasePart") then d.CanCollide=false end
				end
			elseif afNeedCollideRestore and not noClipEnabled then
				afNeedCollideRestore=false
				for _,d in ipairs(char:GetDescendants()) do
					if d:IsA("BasePart") then d.CanCollide=true end
				end
			end
			if afCollectEnabled and not killSequenceBusy then
				farmMovementStep(dt)
			end
			if afKillAllEnabled and not killSequenceBusy then
				if (not afWaitFullBag) or isBagFull() then
					local any=false
					if hasKnife() then
						for _,p in ipairs(Players:GetPlayers()) do
							if p~=player and isInRound(p) then any=true break end
						end
					elseif hasGun() then
						local m=getMurderer()
						any=(m~=nil and isInRound(m))
					end
					if any then doFarmKillAll() end
				end
			end
			if afGrabGunEnabled and not killSequenceBusy and not hasGun() then
				farmGrabGun()
			end
			if afKillAtEnd and not killSequenceBusy and not afEndDone then
				if isBagFull() then
					afEndDone=true
					doFarmEndKill()
				end
			end
		end)
		if not ok and alive then warn("[Hermure farm] "..tostring(err)) end
	end
end)
connect(player.CharacterAdded,function()
	task.wait(0.5)
	if alive then pcall(afResetRound) end
end)

-- ═══════ PERSISTENCE ═══════
connect(player.CharacterAdded,function(char)
	task.wait(1)
	if not alive then return end
	if noClipEnabled then
		for _,d in ipairs(char:GetDescendants()) do
			if d:IsA("BasePart") then d.CanCollide=false end
		end
	end
	if savedSpeed and savedSpeed~=16 then
		local hum=char:FindFirstChildOfClass("Humanoid")
		if hum then hum.WalkSpeed=savedSpeed end
	end
end)

-- ═══════ LOOPS ═══════
task.spawn(function()
	while alive do
		task.wait(0.5)
		if alive and autoKillAllEnabled and hasKnife() and amInRound() then pcall(doKillAll) end
	end
end)
task.spawn(function()
	while alive do
		task.wait(0.4)
		if alive and autoGrabGunEnabled and amInRound() and not hasGun() then
			pcall(grabGun)
		end
	end
end)
pcall(function()
	RunService:BindToRenderStep("HermureAimbot",Enum.RenderPriority.Camera.Value+1,function()
		if alive and aimbotEnabled then pcall(doAimbotTick) end
		if alive and autoShootEnabled then pcall(doAutoShootTick) end
	end)
end)
task.spawn(function()
	while alive do
		task.wait(0.03)
		if alive and noClipEnabled and player.Character then
			for _,d in ipairs(player.Character:GetDescendants()) do
				if d:IsA("BasePart") then d.CanCollide=false end
			end
		end
	end
end)
connect(UserInputService.JumpRequest,function()
	if infiniteJumpEnabled and player.Character then
		local hum=player.Character:FindFirstChildOfClass("Humanoid")
		if hum then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
	end
end)
-- Smooth follow
task.spawn(function()
	while alive do
		RunService.RenderStepped:Wait()
		if alive and followEnabled and not grabBusy and followTarget and followTarget.Character and player.Character then
			local targetRoot=followTarget.Character:FindFirstChild("HumanoidRootPart")
			local myRoot=player.Character:FindFirstChild("HumanoidRootPart")
			if targetRoot and myRoot then
				local desired=targetRoot.CFrame*CFrame.new(0,0,2)
				myRoot.CFrame=myRoot.CFrame:Lerp(desired,0.3)
			end
		end
	end
end)
-- Fly: WASD / camera direction + Space up + LeftControl down.
-- NO input = velocity exactly zero, so you hover in place and never sink.
task.spawn(function()
        while alive do
                RunService.Heartbeat:Wait()
                if not alive then break end
                if flyEnabled and not grabBusy then
                        local char=player.Character
                        local root=char and char:FindFirstChild("HumanoidRootPart")
                        local hum=char and char:FindFirstChildOfClass("Humanoid")
                        if root and hum and hum.Health>0 then
                                local bv=root:FindFirstChild(FLY_V)
                                if not bv then
                                        bv=new("BodyVelocity",{Name=FLY_V,MaxForce=Vector3.new(9e9,9e9,9e9),Velocity=Vector3.zero},root)
                                end
                                local bg=root:FindFirstChild(FLY_G)
                                if not bg then
                                        bg=new("BodyGyro",{Name=FLY_G,MaxTorque=Vector3.new(9e9,9e9,9e9),P=9e4,D=500,CFrame=root.CFrame},root)
                                end
                                -- moves EXACTLY where the camera looks,
                                -- diagonals included: forward follows the FULL
                                -- 3D look vector (look up + W = fly up-forward).
                                -- Space = up, LeftControl = down, no input =
                                -- hover (velocity exactly zero, never sinks).
                                local cam=workspace.CurrentCamera
                                local cf=cam and cam.CFrame
                                local look=cf and cf.LookVector or Vector3.new(0,0,-1)
                                local right=cf and cf.RightVector or Vector3.new(1,0,0)
                                local f,rk=0,0
                                if UserInputService:IsKeyDown(Enum.KeyCode.W) or UserInputService:IsKeyDown(Enum.KeyCode.Up) then f=f+1 end
                                if UserInputService:IsKeyDown(Enum.KeyCode.S) or UserInputService:IsKeyDown(Enum.KeyCode.Down) then f=f-1 end
                                if UserInputService:IsKeyDown(Enum.KeyCode.D) or UserInputService:IsKeyDown(Enum.KeyCode.Right) then rk=rk+1 end
                                if UserInputService:IsKeyDown(Enum.KeyCode.A) or UserInputService:IsKeyDown(Enum.KeyCode.Left) then rk=rk-1 end
                                local dir=look*f+right*rk
                                local vel=Vector3.zero
                                if dir.Magnitude>0.05 then vel=dir.Unit*flySpeed end
                                if UserInputService:IsKeyDown(Enum.KeyCode.Space) then vel=vel+Vector3.new(0,flySpeed,0) end
                                if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then vel=vel-Vector3.new(0,flySpeed,0) end
                                bv.Velocity=vel
                                pcall(function()
                                        local flat=Vector3.new(look.X,0,look.Z)
                                        if flat.Magnitude>0.01 then
                                                bg.CFrame=CFrame.lookAt(root.Position,root.Position+flat.Unit)
                                        end
                                end)
                        end
                end
        end
end)
task.spawn(function()
	while alive do
		task.wait(1)
		if alive and autoFlingEnabled then
			for _,p in ipairs(Players:GetPlayers()) do
				if p and p~=player and p.UserId~=player.UserId and p.Character then
					pcall(flingChar,p.Character)
				end
			end
		end
	end
end)
task.spawn(function()
	local lastAura={}
	while alive do
		task.wait(0.1)
		if alive and flingAuraEnabled and player.Character then
			local myRoot=player.Character:FindFirstChild("HumanoidRootPart")
			if myRoot then
				for _,p in ipairs(Players:GetPlayers()) do
					if p~=player then
						local c=p.Character
						local root=c and c:FindFirstChild("HumanoidRootPart")
						-- touching us (7 studs) sends them extremely far away
						if root and (root.Position-myRoot.Position).Magnitude<7 then
							local now=os.clock()
							if not lastAura[p] or now-lastAura[p]>2.5 then
								lastAura[p]=now
								pcall(touchLaunch,c)
							end
						end
					end
				end
			end
		end
	end
end)

-- ═══════ SETTINGS PAGE / CONFIG SYSTEM ═══════
local activeConfig,autoSaveEnabled,buildPayload,writePayload
do
-- Save / load / rename / delete named configs + defaults + auto load on
-- start + auto save while playing. Uses the executor file APIs when they
-- exist, otherwise an in-memory store for the current session.
label(pages.Settings,314,140,300,24,"CONFIGS",20,C.white,FONT.Bold)
for _,x in ipairs({545,815}) do frame(pages.Settings,x,150,2,H-180,C.line) end
label(pages.Settings,560,140,240,24,"SAVED CONFIGS",20,C.white,FONT.Bold)
label(pages.Settings,830,140,220,24,"OPTIONS",20,C.white,FONT.Bold)

local writefileFn=writefile or _G.writefile
local readfileFn=readfile or _G.readfile
local listfilesFn=listfiles or _G.listfiles
local isfileFn=isfile or _G.isfile
local delfileFn=delfile or _G.delfile
local makefolderFn=makefolder or _G.makefolder
local hasFS=type(writefileFn)=="function" and type(readfileFn)=="function" and type(listfilesFn)=="function" and type(isfileFn)=="function" and type(delfileFn)=="function" and type(makefolderFn)=="function"
local HttpService=game:GetService("HttpService")
local CFG_DIR="Hermure/configs"
local CFG_STATE="Hermure/state.json"
local memConfigs={}
local memState=nil
if hasFS then
        pcall(makefolderFn,"Hermure")
        pcall(makefolderFn,CFG_DIR)
end

local cfgBox=new("TextBox",{
        Position=UDim2.fromOffset(314,196),Size=UDim2.fromOffset(200,40),
        BackgroundColor3=C.btn,BorderSizePixel=0,Text="",TextColor3=C.white,
        TextSize=18,Font=FONT.Medium,TextXAlignment=Enum.TextXAlignment.Left,
        ClearTextOnFocus=false,PlaceholderText="Config name...",
        PlaceholderColor3=C.dim,
},pages.Settings)
corner(cfgBox,9)
new("UIPadding",{PaddingLeft=UDim.new(0,12),PaddingRight=UDim.new(0,12)},cfgBox)

local cfgStatus=label(pages.Settings,314,506,224,90,"",16,C.dim,FONT.Regular)
cfgStatus.TextWrapped=true
local function cfgStatusSet(t,col)
        cfgStatus.Text=t
        cfgStatus.TextColor3=col or C.dim
end

local cfgList=new("ScrollingFrame",{
        Position=UDim2.fromOffset(560,170),Size=UDim2.fromOffset(248,340),
        BackgroundColor3=C.content,BorderSizePixel=0,ScrollBarThickness=5,
        CanvasSize=UDim2.new(0,0,0,0),AutomaticCanvasSize=Enum.AutomaticSize.Y,
        ClipsDescendants=true,
},pages.Settings)
corner(cfgList,9)
new("UIListLayout",{Padding=UDim.new(0,3),SortOrder=Enum.SortOrder.LayoutOrder},cfgList)
new("UIPadding",{PaddingTop=UDim.new(0,4),PaddingBottom=UDim.new(0,4),PaddingLeft=UDim.new(0,4),PaddingRight=UDim.new(0,4)},cfgList)

local selectedConfig=nil
activeConfig=nil
autoSaveEnabled=false
local autoLoadEnabled=false
local refreshList
local rows={}

local function sanitizeName(s)
        s=tostring(s or ""):gsub("^%s+",""):gsub("%s+$","")
        if #s==0 or #s>32 then return nil end
        s=s:gsub("[^%w%-_%. ]","")
        s=s:gsub("^%s+",""):gsub("%s+$","")
        if #s==0 then return nil end
        local lower=s:lower()
        if lower=="state" or lower=="state.json" then return nil end
        return s
end
local function encodeJSON(t)
        local ok,r=pcall(function() return HttpService:JSONEncode(t) end)
        return ok and r or nil
end
local function decodeJSON(s)
        local ok,r=pcall(function() return HttpService:JSONDecode(s) end)
        return ok and r or nil
end
local function cfgPath(n) return CFG_DIR.."/"..n..".json" end
local function configExists(n)
        if hasFS then
                local ok,r=pcall(isfileFn,cfgPath(n))
                return ok and r==true
        end
        return memConfigs[n]~=nil
end
local function listConfigs()
        local out={}
        if hasFS then
                local ok,files=pcall(listfilesFn,CFG_DIR)
                if ok and type(files)=="table" then
                        for _,f in ipairs(files) do
                                local base=tostring(f):gsub("\\","/")
                                local n=base:match("([^/]+)%.json$")
                                if n and n:lower()~="state" then table.insert(out,n) end
                        end
                end
        else
                for n in pairs(memConfigs) do table.insert(out,n) end
        end
        table.sort(out,function(a,b) return a:lower()<b:lower() end)
        return out
end
local function writeState(tbl)
        if not hasFS then memState=tbl return end
        local j=encodeJSON(tbl)
        if j then pcall(writefileFn,CFG_STATE,j) end
end
local function readState()
        if not hasFS then return memState end
        local ok,r=pcall(isfileFn,CFG_STATE)
        if ok and r then
                local okR,c=pcall(readfileFn,CFG_STATE)
                if okR and c then return decodeJSON(c) end
        end
        return nil
end
function buildPayload()
        return {version=CONFIG.Version,settings=snapshotSettings(),time=os.time()}
end
function writePayload(name,payload)
        local j=encodeJSON(payload)
        if not j then return false end
        if hasFS then
                return pcall(writefileFn,cfgPath(name),j)
        end
        memConfigs[name]=j
        return true
end
local function syncState()
        -- merge: keep the saved "last" pointer unless a config is now active
        -- (the option toggles flip this at startup, before any load)
        local s=readState() or {}
        s.last=activeConfig or s.last
        s.autosave=autoSaveEnabled
        s.autoload=autoLoadEnabled
        writeState(s)
end

local function saveConfig(name,quiet)
        name=sanitizeName(name or cfgBox.Text)
        if not name then
                if not quiet then cfgStatusSet("Enter a config name first.",C.danger) end
                return false
        end
        if not writePayload(name,buildPayload()) then
                if not quiet then cfgStatusSet("Could not save '"..name.."'.",C.danger) end
                return false
        end
        activeConfig=name
        syncState()
        if not quiet then cfgStatusSet("Saved '"..name.."'."..(hasFS and "" or " (memory only)"),C.white) end
        refreshList()
        return true
end
local function loadConfig(name,quiet)
        name=sanitizeName(name)
        if not name then return false end
        local payload=nil
        if hasFS then
                local ok,e=pcall(isfileFn,cfgPath(name))
                if ok and e then
                        local okR,c=pcall(readfileFn,cfgPath(name))
                        payload=okR and c and decodeJSON(c)
                end
        else
                payload=memConfigs[name] and decodeJSON(memConfigs[name])
        end
        if type(payload)~="table" or type(payload.settings)~="table" then
                if not quiet then cfgStatusSet("Config '"..name.."' not found.",C.danger) end
                return false
        end
        local n=applySettings(payload.settings)
        activeConfig=name
        syncState()
        if not quiet then cfgStatusSet("Loaded '"..name.."' ("..tostring(n).." settings).",C.white) end
        refreshList()
        return true
end
local function deleteConfig(name)
        name=sanitizeName(name or selectedConfig)
        if not name then cfgStatusSet("Select a config to delete.",C.danger) return end
        if hasFS then
                local ok=pcall(delfileFn,cfgPath(name))
                if not ok then cfgStatusSet("Could not delete '"..name.."'.",C.danger) return end
        else
                memConfigs[name]=nil
        end
        if activeConfig==name then activeConfig=nil end
        if selectedConfig==name then selectedConfig=nil end
        local sDel=readState() or {}
        if sDel.last==name then sDel.last=nil end
        writeState(sDel)
        syncState()
        cfgStatusSet("Deleted '"..name.."'.",C.white)
        refreshList()
end
local function renameConfig(old,new)
        old=sanitizeName(old or selectedConfig)
        new=sanitizeName(new or cfgBox.Text)
        if not old then cfgStatusSet("Select a config to rename.",C.danger) return end
        if not new then cfgStatusSet("Type the new name above.",C.danger) return end
        if old==new then cfgStatusSet("Name unchanged.",C.dim) return end
        if configExists(new) then cfgStatusSet("'"..new.."' already exists.",C.danger) return end
        if hasFS then
                local ok,e=pcall(isfileFn,cfgPath(old))
                if not (ok and e) then cfgStatusSet("No config '"..old.."'.",C.danger) return end
                local okR,c=pcall(readfileFn,cfgPath(old))
                if not okR then cfgStatusSet("Could not read '"..old.."'.",C.danger) return end
                pcall(writefileFn,cfgPath(new),c)
                pcall(delfileFn,cfgPath(old))
        else
                local c=memConfigs[old]
                if not c then cfgStatusSet("No config '"..old.."'.",C.danger) return end
                memConfigs[new]=c
                memConfigs[old]=nil
        end
        if activeConfig==old then activeConfig=new end
        if selectedConfig==old then selectedConfig=new end
        syncState()
        cfgStatusSet("Renamed to '"..new.."'.",C.white)
        refreshList()
end

local activeLabel=label(pages.Settings,830,284,220,22,"Active: none",17,C.soft,FONT.Medium)
local storageLabel=label(pages.Settings,830,308,220,44,hasFS and "Storage: executor files (saved between sessions)." or "Storage: memory only, this session (no file API on this executor).",16,C.dim,FONT.Regular)
storageLabel.TextWrapped=true

local function refreshListFn()
        for _,r in ipairs(rows) do r:Destroy() end
        rows={}
        for _,name in ipairs(listConfigs()) do
                local rb=button(cfgList,0,0,240,34,C.btn,7)
                local rl=label(rb,10,0,220,34,name,17,name==activeConfig and C.white or C.grey,FONT.Medium)
                local function paintRow()
                        rb.BackgroundColor3=(selectedConfig==name) and C.selected or C.btn
                        rl.TextColor3=(name==activeConfig) and C.white or C.grey
                end
                rb.paint=paintRow
                connect(rb.Activated,function()
                        selectedConfig=name
                        cfgBox.Text=name
                        for _,r2 in ipairs(rows) do
                                if r2.paint then pcall(r2.paint) end
                        end
                        paintRow()
                end)
                paintRow()
                table.insert(rows,rb)
        end
        activeLabel.Text="Active: "..(activeConfig or "none")
end
refreshList=refreshListFn

makeAction(pages.Settings,314,246,200,"Save Config",function() saveConfig(cfgBox.Text) end)
makeAction(pages.Settings,314,298,200,"Load Selected",function() loadConfig(selectedConfig or cfgBox.Text) end)
makeAction(pages.Settings,314,350,200,"Rename Selected",function() renameConfig(selectedConfig,cfgBox.Text) end)
makeAction(pages.Settings,314,402,200,"Delete Selected",function() deleteConfig(selectedConfig) end)
makeAction(pages.Settings,314,454,200,"Defaults",function()
        local n=resetAllSettings()
        activeConfig=nil
        local sDef=readState() or {}
        sDef.last=nil
        writeState(sDef)
        refreshList()
        cfgStatusSet("Defaults restored ("..tostring(n).." settings).",C.white)
end)

local autoLoadT=makeToggle(pages.Settings,830,170,200,"Auto Load Configs",function(v)
        autoLoadEnabled=v
        syncState()
end)
local autoSaveT=makeToggle(pages.Settings,830,222,200,"Auto Save Configs",function(v)
        autoSaveEnabled=v
        syncState()
end)
local startState=readState() or {}
autoLoadT.setValue(startState.autoload==true)
autoSaveT.setValue(startState.autosave==true)
refreshListFn()
cfgStatusSet(hasFS and "Type a name and press Save Config." or "No file API: configs live in memory for this session.",C.dim)

-- AUTO SAVE: flush the active config every 10s while playing
task.spawn(function()
        while alive do
                task.wait(10)
                if alive and autoSaveEnabled and activeConfig then
                        pcall(writePayload,activeConfig,buildPayload())
                end
        end
end)
-- AUTO LOAD: restore the last active config shortly after injection
task.spawn(function()
        task.wait(2)
        if not alive then return end
        local s=readState()
        if s and s.autoload and s.last and configExists(s.last) then
                if loadConfig(s.last,true) then
                        cfgStatusSet("Auto-loaded '"..tostring(s.last).."'.",C.soft)
                end
        end
end)

end
-- ═══════ MINIMIZE / DRAG / UNLOAD ═══════
do
local mini=button(gui,0,0,72,72,C.panel,18)
mini.AnchorPoint=Vector2.new(0.5,0.5)
mini.Position=UDim2.new(0,70,0.5,0)
mini.Visible=false
stroke(mini,C.stroke)
local miniScale=new("UIScale",{Scale=0},mini)
logo(mini,16,17,40)
local minimized,busy=false,false
local savedPosition=window.Position
local function minimize()
	if busy or minimized then return end
	busy,minimized=true,true
	savedPosition=window.Position
	tween(window,0.3,{Position=mini.Position},Enum.EasingStyle.Quart,Enum.EasingDirection.In)
	tween(windowScale,0.3,{Scale=0.05},Enum.EasingStyle.Quart,Enum.EasingDirection.In)
	task.wait(0.3)
	if not alive then return end
	window.Visible=false
	mini.Visible=true
	miniScale.Scale=0
	tween(miniScale,0.35,{Scale=1},Enum.EasingStyle.Back)
	task.wait(0.35)
	busy=false
end
local function restore()
	if busy or not minimized then return end
	busy=true
	tween(miniScale,0.15,{Scale=0},Enum.EasingStyle.Quad,Enum.EasingDirection.In)
	task.wait(0.15)
	if not alive then return end
	mini.Visible=false
	window.Position=mini.Position
	window.Visible=true
	tween(window,0.35,{Position=savedPosition})
	tween(windowScale,0.35,{Scale=fitScale()},Enum.EasingStyle.Back)
	task.wait(0.35)
	minimized,busy=false,false
end
local function draggable(handle,target,onClick,canDrag)
	local active,startInput,startPosition,moved
	connect(handle.InputBegan,function(input)
		if input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch then
			if canDrag and not canDrag() then return end
			active,moved=input,false
			startInput,startPosition=input.Position,target.Position
		end
	end)
	connect(UserInputService.InputChanged,function(input)
		if active and (input==active or input.UserInputType==Enum.UserInputType.MouseMovement) then
			local delta=input.Position-startInput
			if delta.Magnitude>8 then moved=true end
			if moved then
				target.Position=UDim2.new(startPosition.X.Scale,startPosition.X.Offset+delta.X,startPosition.Y.Scale,startPosition.Y.Offset+delta.Y)
			end
		end
	end)
	connect(UserInputService.InputEnded,function(input)
		if active and (input==active or input.UserInputType==Enum.UserInputType.MouseButton1) then
			active=nil
			if not moved and onClick then onClick() end
		end
	end)
end
connect(minButton.Activated,minimize)
draggable(mini,mini,restore)
draggable(header,window,nil,function() return not busy end)
local function unload()
	if not alive then return end
	alive=false
	-- AUTO SAVE on unload: flush the active config one last time
	pcall(function()
		if autoSaveEnabled and activeConfig then writePayload(activeConfig,buildPayload()) end
	end)
	pcall(function() RunService:UnbindFromRenderStep("HermureAimbot") end)
	pcall(function() flyEnabled=false; flyCleanup() end)
	pcall(function() if flags.Xray then restoreXray() end end)
	for _,c in ipairs(connections) do c:Disconnect() end
	connections={}
	for p in pairs(esp) do removeESP(p) end
	gui:Destroy()
	_G.HermureUnload=nil
end
_G.HermureUnload=unload
local overlay=button(window,0,0,W,H,Color3.new(0,0,0),14)
overlay.BackgroundTransparency=0.35
overlay.ZIndex=10
overlay.Visible=false
local dialog=frame(overlay,0,0,460,214,C.panel,14)
dialog.AnchorPoint=Vector2.new(0.5,0.5)
dialog.Position=UDim2.fromScale(0.5,0.5)
dialog.Active=true
stroke(dialog,C.stroke)
local dialogScale=new("UIScale",{},dialog)
local question=label(dialog,0,30,460,36,"Close the menu?",32,C.white,FONT.Bold)
question.TextXAlignment=Enum.TextXAlignment.Center
local info=label(dialog,0,76,460,26,"It will be completely unloaded.",21,C.grey,FONT.Regular)
info.TextXAlignment=Enum.TextXAlignment.Center
local function dialogButton(x,text,color)
	local b=button(dialog,x,136,200,50,color,9)
	local t=label(b,0,0,200,50,text,23,C.white,FONT.Bold)
	t.TextXAlignment=Enum.TextXAlignment.Center
	return b
end
local cancel=dialogButton(22,"Cancel",C.selected)
local confirm=dialogButton(238,"Close",C.danger)
connect(closeButton.Activated,function()
	if busy then return end
	overlay.Visible=true
	dialogScale.Scale=0.8
	tween(dialogScale,0.25,{Scale=1},Enum.EasingStyle.Back)
end)
connect(cancel.Activated,function() overlay.Visible=false end)
connect(confirm.Activated,function()
	if busy then return end
	busy=true
	tween(windowScale,0.22,{Scale=0},Enum.EasingStyle.Back,Enum.EasingDirection.In)
	task.wait(0.22)
	unload()
end)
windowScale.Scale=fitScale()
connect(gui:GetPropertyChangedSignal("AbsoluteSize"),function()
	if not minimized then windowScale.Scale=fitScale() end
end)
end
