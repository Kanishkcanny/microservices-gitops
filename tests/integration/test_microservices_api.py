
import os

import httpx


USER_SERVICE_URL = os.getenv(
    "USER_SERVICE_URL",
    "http://127.0.0.1:18001"
)

ORDER_SERVICE_URL = os.getenv(
    "ORDER_SERVICE_URL",
    "http://127.0.0.1:18002"
)

TIMEOUT = 5.0


def test_user_service_health():
    response = httpx.get(
        f"{USER_SERVICE_URL}/health",
        timeout=TIMEOUT
    )

    assert response.status_code == 200
    assert response.json()["status"] == "healthy"


def test_get_existing_user():
    response = httpx.get(
        f"{USER_SERVICE_URL}/users/1",
        timeout=TIMEOUT
    )

    assert response.status_code == 200
    assert response.json()["name"] == "Kanishka"


def test_get_nonexistent_user():
    response = httpx.get(
        f"{USER_SERVICE_URL}/users/999",
        timeout=TIMEOUT
    )

    assert response.status_code == 404


def test_order_service_health():
    response = httpx.get(
        f"{ORDER_SERVICE_URL}/health",
        timeout=TIMEOUT
    )

    assert response.status_code == 200
    assert response.json()["status"] == "healthy"


def test_get_existing_order():
    response = httpx.get(
        f"{ORDER_SERVICE_URL}/orders/101",
        timeout=TIMEOUT
    )

    assert response.status_code == 200
    assert response.json()["product"] == "Laptop"


def test_order_service_communicates_with_user_service():
    response = httpx.get(
        f"{ORDER_SERVICE_URL}/orders/101/details",
        timeout=TIMEOUT
    )

    assert response.status_code == 200

    data = response.json()

    assert data["order"]["id"] == 101
    assert data["order"]["product"] == "Laptop"
    assert data["user"]["id"] == 1
    assert data["user"]["name"] == "Kanishka"


def test_get_nonexistent_order():
    response = httpx.get(
        f"{ORDER_SERVICE_URL}/orders/999",
        timeout=TIMEOUT
    )

    assert response.status_code == 404


def test_order_details_for_nonexistent_order():
    response = httpx.get(
        f"{ORDER_SERVICE_URL}/orders/999/details",
        timeout=TIMEOUT
    )

    assert response.status_code == 404
