from validator import check_amount, check_row

def test_good_amount():
    assert check_amount("9839.64") == "ok"

def test_text_is_rejected():
    assert check_amount("abc") == "not a number"

def test_zero_is_flagged():
    row = {"type": "CASH_OUT", "amount": "0"}
    assert check_row(row) == ([], ["zero amount"])

def test_negative_is_rejected():
    row = {"type": "PAYMENT", "amount": "-5"}
    assert check_row(row) == (["amount negative"], [])