local Core = exports.vorp_core:GetCore()

RegisterNetEvent("store:submitRating")
AddEventHandler("store:submitRating", function(storeName, review, rating_value)
    local sourcePlayer = source -- ID של השחקן
    local user = Core.getUser(sourcePlayer)
    
    if user then
        local character = user.getUsedCharacter
        if character then
            local fullName = character.firstname .. " " .. character.lastname
            local message = fullName .. " wrote a review for **" .. storeName .. "**:\n\n" .. 
                "**Review:** " .. review .. "\n" .. 
                "**Rating:** " .. tostring(rating_value) .. "/5"
            print(rating_value)
            Core.AddWebhook(
                storeName,
                Config.Webhook.Link,
                message,
                16711680,
                Config.Webhook.WHname,
                Config.Webhook.Logo,
                Config.Webhook.Logo,
                Config.Webhook.Logo
            )
            Core.NotifyObjective(source, "Thank you for submitting a review", 4000)
            
            print("Webhook sent for " .. fullName)
        else
            print("Character not found for player ID " .. sourcePlayer)
        end
    else
        print("User not found for player ID " .. sourcePlayer)
    end
end)
