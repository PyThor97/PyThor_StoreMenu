local FeatherMenu = exports['feather-menu'].initiate()
local Animations = exports.vorp_animations.initiate()
local Core = exports.vorp_core:GetCore()
local BccUtils = exports['bcc-utils'].initiate()

StoreMenuPrompt = BccUtils.Prompts:SetupPromptGroup()
StorePrompt = StoreMenuPrompt:RegisterPrompt("Check this store", 0x760A9C6F, 1,
                                             1, true, 'click')

--if devmode true there will be prints
local function DevPrint(...) if Config.DevMode then print("[DEV MODE]", ...) end end


for _, v in ipairs(Config.Locations) do
    -- main menu
    local StoreMenu = FeatherMenu:RegisterMenu(v.id .. 'menu', {
        top = '40%',
        left = '20%',
        ['720width'] = '500px',
        ['1080width'] = '600px',
        ['2kwidth'] = '700px',
        ['4kwidth'] = '900px',
        style = {},
        contentslot = {style = {['height'] = '300px', ['min-height'] = '300px'}},
        draggable = true,
        canclose = true
    }, {
        opened = function() Animations.startAnimation('readnewspaper') end,
        closed = function() Animations.endAnimation('readnewspaper') end
    })

    local MainPage = StoreMenu:RegisterPage('main:page')

    MainPage:RegisterElement('header', {
        value = v.storeName,
        slot = "header",
        style = {['color'] = '#FFD700', ['text-align'] = 'center'}
    })
    -- pic menu
    local PicMenu = FeatherMenu:RegisterMenu(v.id .. 'PicMenu', {
        top = '20%',
        left = '20%',
        ['720width'] = '500px',
        ['1080width'] = '600px',
        ['2kwidth'] = '700px',
        ['4kwidth'] = '900px',
        style = {},
        contentslot = {
            style = { -- This style is what is currently making the content slot scoped and scrollable. If you delete this, it will make the content height dynamic to its inner content.
                ['height'] = '800px',
                ['min-height'] = '600px'
            }
        },

        draggable = true
    }, {
        opened = function() Animations.startAnimation('readnewspaper') end,
        closed = function() Animations.endAnimation('readnewspaper') end
    })

    local PicPage = PicMenu:RegisterPage('first:page')

    PicPage:RegisterElement('header', {
        value = v.storeName .. ' Menu',
        slot = "header",
        style = {}
    })

    PicPage:RegisterElement('html', {
        value = {
            [[
            <img src="]] .. v.pic ..
                [[" alt="Store Menu" style="width: 100%; height: 100%; object-fit: cover;" />
            ]]
        },
        style = {
            ['background-color'] = '#000000' -- Optional: Background for the image
        }
    })

    PicPage:RegisterElement('button',{
        label = 'Return',
        style = {},
        slot = 'footer',
        sound = {action = "SELECT", soundset = "RDRO_Character_Creator_Sounds"}

    },function ()
        PicMenu:Close({
            sound = {
                action = "SELECT",
                soundset = "RDRO_Character_Creator_Sounds"
            }
        })
    end)
    MainPage:RegisterElement('button', {
        label = "Check store menu",
        style = {},
        sound = {action = "SELECT", soundset = "RDRO_Character_Creator_Sounds"}
    }, function()
        DevPrint('Viewing menu for:', v.storeName)
        PicMenu:Open({startupPage = PicPage})
    end)

    local RatingPage = StoreMenu:RegisterPage('rating:page')

    RatingPage:RegisterElement('header', {
        value = 'Rate ' .. v.storeName,
        slot = "header",
        style = {}
    })

   local rating_value = 0
    RatingPage:RegisterElement('slider', {
        label = "Your rating",
        start = 3,
        min = 1,
        max = 5,
        steps = 1,
        sound = {action = "SELECT", soundset = "RDRO_Character_Creator_Sounds"},
        persist = true
    }, function(data)
        rating_value = data.value
        DevPrint('rating value changed to: ' .. rating_value)
     end)

    local inputValue = ''
    RatingPage:RegisterElement('textarea', {
        label = "Share your experience",
        placeholder = "Type here",
        rows = "4",
        -- cols = "14",
        resize = false,
        style = {}
    }, function(data)
        DevPrint("Input Triggered: ", data.value)
        inputValue = data.value
    end)

    RatingPage:RegisterElement('button', {
        label = "Submit",
        style = {},
        sound = {action = "SELECT", soundset = "RDRO_Character_Creator_Sounds"}
    }, function()
        if inputValue ~= '' then
            DevPrint(rating_value)
            TriggerServerEvent("store:submitRating", v.storeName, inputValue, rating_value)
        else
            Core.NotifyTip("You have to write something", 4000)
        end

    end)

    -- rating button
    MainPage:RegisterElement('button', {
        label = "Rate this store",
        style = {},
        sound = {action = "SELECT", soundset = "RDRO_Character_Creator_Sounds"}
    }, function()
        DevPrint('Rating menu for:', v.storeName)
        RatingPage:RouteTo()
    end)

    -- prompts and interaction
    Citizen.CreateThread(function()
        while true do
            Wait(1)
            local playerCoords = GetEntityCoords(PlayerPedId())
            local dist = #(playerCoords - v.coords)
            if dist < 1 then
                StoreMenuPrompt:ShowGroup('Press G')
                if StorePrompt:HasCompleted() then
                    StoreMenu:Open({startupPage = MainPage})
                end
            end
        end
    end)

    Citizen.CreateThread(function()
        while true do
            Wait(0) 
            local playerPed = PlayerPedId() -- מזהה את הישות של השחקן
            local playerCoords = GetEntityCoords(playerPed) -- לוקח את הקואורדינטות של השחקן
    
            for _, v in ipairs(Config.Locations) do
                local dist = #(playerCoords - v.coords) -- מחשב את המרחק לנקודה
                if dist <= 3.0 then -- בודק אם השחקן בטווח של 5 מטרים
                    -- מציג טקסט תלת מימדי אם השחקן קרוב לנקודה
                    BccUtils.Misc.DrawText3D(v.coords.x, v.coords.y, v.coords.z, "Shop Menu")
                end
            end
        end
    end)
end
