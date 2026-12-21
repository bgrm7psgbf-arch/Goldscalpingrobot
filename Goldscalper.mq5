Goldscalper.mq5
 //@version=6
indicator("Gold Scalping Signal Assistant", overlay=true, max_labels_count=500)

// SETTINGS
fastLength = input.int(50, "Fast EMA")
slowLength = input.int(200, "Slow EMA")
rsiLength = input.int(14, "RSI Period")
atrLength = input.int(14, "ATR Period")
riskATR = input.float(1.5, "Stop Loss ATR")
rewardRisk = input.float(2.0, "Reward/Risk")
maxSignals = input.int(2, "Maximum daily signals")

// INDICATORS
emaFast = ta.ema(close, fastLength)
emaSlow = ta.ema(close, slowLength)
rsiValue = ta.rsi(close, rsiLength)
atrValue = ta.atr(atrLength)

// DAILY SIGNAL LIMIT
var int signalsToday = 0
newDay = timeframe.change("D")
if newDay
    signalsToday := 0

// SIGNAL CONDITIONS
buySetup = emaFast > emaSlow and close > emaFast and ta.crossover(rsiValue, 50)
sellSetup = emaFast < emaSlow and close < emaFast and ta.crossunder(rsiValue, 50)

buySignal = barstate.isconfirmed and buySetup and signalsToday < maxSignals
sellSignal = barstate.isconfirmed and sellSetup and signalsToday < maxSignals

// STOP LOSS AND TAKE PROFIT
var float stopPrice = na
var float targetPrice = na

if buySignal
    signalsToday += 1
    stopPrice := close - atrValue * riskATR
    targetPrice := close + (close - stopPrice) * rewardRisk
    label.new(bar_index, low, "BUY\nEntry: " + str.tostring(close, format.mintick) + "\nSL: " + str.tostring(stopPrice, format.mintick) + "\nTP: " + str.tostring(targetPrice, format.mintick), style=label.style_label_up, color=color.green, textcolor=color.white)

if sellSignal
    signalsToday += 1
    stopPrice := close + atrValue * riskATR
    targetPrice := close - (stopPrice - close) * rewardRisk
    label.new(bar_index, high, "SELL\nEntry: " + str.tostring(close, format.mintick) + "\nSL: " + str.tostring(stopPrice, format.mintick) + "\nTP: " + str.tostring(targetPrice, format.mintick), style=label.style_label_down, color=color.red, textcolor=color.white)

// CHART
plot(emaFast, "EMA 50", color=color.orange)
plot(emaSlow, "EMA 200", color=color.blue)

// ALERTS
alertcondition(buySignal, "Gold BUY Signal", "Potential XAUUSD BUY setup")
alertcondition(sellSignal, "Gold SELL Signal", "Potential XAUUSD SELL setup")
