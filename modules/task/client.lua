Task = {}

if not rawget(_G, 'lib') then
    include('ox_lib', 'init')
end

if not lib then
    return
end

function ConvertTasklist()
    local formattedTasks = {}
    for taskIndex, taskConfig in ipairs(config.taskList) do
        table.insert(formattedTasks, {
            id = taskIndex,
            title = locale('ui.task') .. ' ' .. taskIndex,
            title2 = taskConfig.taskTitle,
            description = taskConfig.taskDescription,
            goal = taskConfig.goal,
            current = taskConfig.current,
            reward = taskConfig.reward,
        })
    end
    return formattedTasks
end

RegisterNUICallback('completeTask', function(data, cb)
    local rewardXP = data.task.reward
    Functions.Notify(locale('task_completed', rewardXP), 'success')
    TriggerServerEvent('dusa_fishing:addXP', rewardXP)

    for taskIndex, _ in pairs(config.taskList) do
        if taskIndex == data.task.id then
            table.remove(config.taskList, taskIndex)
        end
    end

    cb('ok')
end)

function AddProgressToTask(taskId)
    for taskIndex, taskConfig in pairs(config.taskList) do
        if taskIndex == taskId then
            if taskConfig.current <= taskConfig.goal then
                taskConfig.current = taskConfig.current + 1
            end
        end
    end
    return true
end

return Task
