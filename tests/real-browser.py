"""Optional actual-browser QA. Run on a PC with Playwright/Chromium installed."""
from pathlib import Path
from playwright.sync_api import sync_playwright
base=Path(__file__).resolve().parents[1]
with sync_playwright() as p:
    browser=p.chromium.launch(headless=False)
    page=browser.new_page(viewport={"width":1366,"height":768})
    errors=[]
    page.on("pageerror",lambda e: errors.append(str(e)))
    page.goto((base/"LA-GARRIGA-VICE-404.html").as_uri())
    page.wait_for_function("window.__LG404", timeout=60000)
    assert page.evaluate("window.__LG404.state().map")=="osm"
    page.locator("#start").click()
    before=page.evaluate("window.__LG404.state().vehicle")
    page.keyboard.down("w");page.wait_for_timeout(1700);page.keyboard.up("w")
    after=page.evaluate("window.__LG404.state().vehicle")
    assert abs(after["z"]-before["z"])+abs(after["x"]-before["x"])>1
    page.locator("#garage").click();assert page.locator("[data-car]").count()==6
    page.locator("[data-car=ion]").click()
    assert page.evaluate("window.__LG404.state().car")=="ion"
    page.locator("#enter").click();assert page.evaluate("window.__LG404.state().mode")=="walk"
    page.locator("#enter").click();assert page.evaluate("window.__LG404.state().mode")=="drive"
    page.locator("#camera").click();page.locator("#camera").click()
    assert page.evaluate("window.__LG404.state().view")==2
    page.locator("#route").click();assert page.locator("[data-mission]").count()==6
    page.locator("[data-mission=courier]").click()
    assert page.evaluate("window.__LG404.state().route.length")==2
    page.locator("#route").click();page.locator("#cancelmission").click()
    page.locator("#interiors").click();page.locator("#roomlist button").nth(1).click()
    assert page.evaluate("window.__LG404.state().interior")=="lounge"
    page.locator("#enter").click();assert page.evaluate("window.__LG404.state().map")=="osm"
    page.locator("#settings").click();page.locator("#quality").select_option("low");page.locator("#resume").click()
    assert not errors, errors
    page.screenshot(path=str(base/"PRUEBA-NAVEGADOR-RC3.png"))
    browser.close()
    print("Browser smoke passed; manual play, hardware and sustained FPS still required.")
