using Plots

freqs = [10, 100, 400]            # Три частоты: пропускание, срез, подавление
stop_times = [0.5, 0.05, 0.0125]  # Ровно 5 периодов на каждом графике
step_sizes = [5e-4, 1e-4, 2e-5]   # Оптимальный шаг для каждой частоты
plots_array = []

for i in 1:3
    f = freqs[i]
    
    # Меняем частоту прямо в блоке источника и обновляем параметры времени
    engee.set_param!("low-pass filter/Источник переменного напряжения", "frequency" => Dict("value" => f, "unit" => "Hz"))    
    engee.set_param!("low-pass filter", "StopTime" => stop_times[i], "FixedStep" => step_sizes[i])
    res = engee.run("low-pass filter")
    
    # Достаем данные датчиков (проверьте точные имена сигналов в res)
    t = res["Input"].time
    u_in = res["Input"].value
    u_out = res["Output"].value
    
    
    # Настраиваем красивый график без наложения подписей
    p = plot(
        t, [u_in u_out],
        label = (i == 1 ? ["Вход" "Выход"] : false), # Легенда только на верхнем графике
        title = "Частота $(f) Гц",
        titlefontsize = 11,
        xlabel = (i == 3 ? "Время, с" : ""),          # Подпись оси X только внизу
        ylabel = "Напряжение, В",
        ylims = (-11, 11),
        lw = 2,
        legend = :topright
    )
    push!(plots_array, p)
end

# Собираем 3 графика с увеличенными отступами (margin)
plot(
    plots_array...,
    layout = (3, 1),
    size = (850, 850),
    left_margin = 10Plots.mm,
    bottom_margin = 6Plots.mm,
    top_margin = 4Plots.mm
)