function LoadLocaleFile(resourceName, filePath)
    local fileContents = LoadResourceFile(resourceName, filePath)

    if not fileContents then
        print('Error: Unable to load file ' .. filePath)
        return nil
    end

    return json.decode(fileContents)
end

function InitializeUiLocales()
    local loadedLocaleData = LoadLocaleFile(GetCurrentResourceName(), 'locales/' .. config.locale .. '.json')

    if not loadedLocaleData then
        loadedLocaleData = LoadLocaleFile(GetCurrentResourceName(), 'locales/en.json')
    end

    if loadedLocaleData and loadedLocaleData.ui then
        for localeKey, localeValue in pairs(loadedLocaleData.ui) do
            ui_locales[localeKey] = localeValue
        end
    else
        print('Error: Locale data not found or invalid.')
    end
end

ui_locales = {}
InitializeUiLocales()
