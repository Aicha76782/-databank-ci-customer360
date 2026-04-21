import pandas as pd
import random
from datetime import datetime, timedelta
from openpyxl import load_workbook
import os

EXCEL_FILE = "Analytics engineer challenge - starter_dataset.xlsx"
OUTPUT_DIR = "csv_powerbi"
random.seed(42)

wb = load_workbook(EXCEL_FILE, read_only=True)
cids = [r[0] for r in wb['Customers'].iter_rows(min_row=2, values_only=True) if r[0]]
print(f" {len(cids)} clients chargés")

os.makedirs(OUTPUT_DIR, exist_ok=True)

def rd(n=180):
    return (datetime.now()-timedelta(days=random.randint(1,n))).strftime('%Y-%m-%d')

# email_feedback
rows = []
for i in range(1, 40):
    rows.append({
        'feedback_id': f'EF{i:04d}',
        'customer_id': random.choice(cids),
        'feedback_date': rd(),
        'sentiment': random.choice(['positif','negatif','neutre']),
        'rating': random.randint(1, 5),
        'responded_flag': random.choice([True, False]),
        'response_time_hours': random.randint(1, 72)
    })
pd.DataFrame(rows).to_csv(f'{OUTPUT_DIR}/email_feedback.csv', index=False)
print("email_feedback.csv généré")

# agent_notes
rows = []
for i, c in enumerate(cids, 1):
    rows.append({
        'note_id': f'AN{i:04d}',
        'customer_id': c,
        'note_date': rd(),
        'agent_id': random.choice(['Agent_01','Agent_02','Agent_03']),
        'note_type': random.choice(['Appel','Visite','Chat']),
        'priority': random.choice(['haute','moyenne','basse']),
        'resolved': random.choice([True, False])
    })
pd.DataFrame(rows).to_csv(f'{OUTPUT_DIR}/agent_notes.csv', index=False)
print("agent_notes.csv généré")

print("\TERMINE !")