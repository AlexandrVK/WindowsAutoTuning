@echo off
:: Установить часовой пояс Украины: FLE Standard Time (UTC+02:00 зима / UTC+03:00 лето)
:: Set Ukraine time zone: FLE Standard Time (UTC+02:00 winter / UTC+03:00 summer)
::
:: УРОВЕНЬ 1 / LEVEL 1 — GUI (полностью обратимо / fully reversible in GUI):
::   RU: Параметры (Win+I) -> Время и язык -> Дата и время
::       -> Часовой пояс: «(UTC+02:00) Хельсинки, Киев, Рига, София, Таллин, Вильнюс»
::   EN: Settings (Win+I) -> Time & language -> Date & time
::       -> Time zone: "(UTC+02:00) Helsinki, Kyiv, Riga, Sofia, Tallinn, Vilnius"
::
:: Что изменено / What changed:
::   До / Before:    Часовой пояс, выбранный при установке Windows
::   После / After:  tzutil /s "FLE Standard Time"

tzutil /s "FLE Standard Time"
