using Plots

# Сетка из 25 частот в логарифмическом масштабе от 5 Гц до 2000 Гц
freqs = 10 .^ range(log10(5), log10(2000), length=25)
gain_db = Float64[]

for f in freqs
    # Для каждой частоты берем 8 периодов, чтобы переходный процесс успел затухнуть
    t_stop = max(8 / f, 0.05)
    dt = 1 / (100 * f) # 100 точек на один период
    
    engee.set_param!("low-pass filter/Источник переменного напряжения", "frequency" => Dict("value" => f, "unit" => "Hz"))
    engee.set_param!("low-pass filter", "StopTime" => t_stop, "FixedStep" => dt)
    
    res = engee.run("low-pass filter")
    
    u_in = res["Input"].value
    u_out = res["Output"].value
    
    # Берем только вторую половину симуляции (установившийся режим без скачка в начале)
    half_idx = div(length(u_out), 2)
    amp_in = maximum(abs.(u_in[half_idx:end]))
    amp_out = maximum(abs.(u_out[half_idx:end]))
    
    # Считаем коэффициент передачи в децибелах: 20 * lg(U_вых / U_вх)
    push!(gain_db, 20 * log10(amp_out / amp_in))
end

# Строим график АЧХ
plot(
    freqs, gain_db,
    xscale = :log10,
    marker = :circle,
    markersize = 4,
    lw = 2.5,
    color = :royalblue,
    title = "Амплитудно-частотная характеристика (АЧХ) ФНЧ",
    xlabel = "Частота, Гц (логарифмическая шкала)",
    ylabel = "Коэффициент передачи, дБ",
    legend = false,
    grid = true,
    minorgrid = true,
    size = (850, 500),
    left_margin = 10Plots.mm,
    bottom_margin = 8Plots.mm
)
