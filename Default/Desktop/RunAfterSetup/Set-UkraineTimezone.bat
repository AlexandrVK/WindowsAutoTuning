@echo off
:: Установить часовой пояс Украины: FLE Standard Time (UTC+2 зима / UTC+3 лето)
::
:: УРОВЕНЬ 1 - GUI:
::   Параметры (Win+I) -> Время и язык -> Дата и время
::   -> Часовой пояс: "(UTC+02:00) Хельсинки, Киев, Рига, София, Таллин, Вильнюс"
::
:: Команда: tzutil /s "FLE Standard Time"
:: До изменения: часовой пояс как при установке Windows
:: После: FLE Standard Time

tzutil /s "FLE Standard Time"
