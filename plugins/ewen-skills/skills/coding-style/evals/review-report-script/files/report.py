import csv
import logging


def get_rows(path):
    if path is None:
        raise ValueError("path is None")
    if not isinstance(path, str):
        raise TypeError("path must be a string")
    try:
        with open(path) as f:
            return list(csv.DictReader(f))
    except Exception as e:
        logging.warning("could not read %s: %s", path, e)
        return []


def is_paid(row):
    return row["status"] == "paid"


def match(invoices, clients):
    out = []
    for invoice in invoices:
        if invoice is not None:
            if is_paid(invoice):
                for client in clients:
                    if client is not None:
                        if client["id"] == invoice["client_id"]:
                            out.append({**invoice, "country": client["country"]})
    paid = [i for i in invoices if is_paid(i)]
    if len(out) != len(paid):
        raise ValueError(f"{len(paid)} paid invoices but {len(out)} matched a client")
    return out


def summarise(rows):
    return {c: round(sum(float(r["total"]) for r in rows if r["country"] == c), 2) for c in sorted({r["country"] for r in rows})} if rows else {}


def main():
    print(summarise(match(get_rows("invoices.csv"), get_rows("clients.csv"))))


main()
