from decimal import Decimal, InvalidOperation

def check_amount(text):
    try:
        amount = Decimal(text)
    except InvalidOperation:
        return "not a number"

    if not amount.is_finite():
        return "not a number"

    if amount < 0:
        return "negative"

    return "ok"

VALID_TYPES = {"CASH_IN", "CASH_OUT", "DEBIT", "PAYMENT", "TRANSFER"}

def check_row(row):
    errors = []
    flags = []

    amount_result = check_amount(row["amount"])
    if amount_result != "ok":
        errors.append("amount " + amount_result)
    elif Decimal(row["amount"]) == 0:
        flags.append("zero amount")

    if row["type"] not in VALID_TYPES:
        errors.append("unknown type")

    return errors, flags

if __name__ == "__main__":
    for value in ["9839.64", "abc", "", "-50", "0", "NaN"]:
        print(repr(value), "->", check_amount(value))