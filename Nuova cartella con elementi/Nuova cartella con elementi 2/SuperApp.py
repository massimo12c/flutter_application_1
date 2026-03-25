import os
import subprocess
import tkinter as tk
from tkinter import messagebox

def cerca_e_mostra():
    cosa_cerchi = voce_ricerca.get().lower()
    lista_risultati.delete(0, tk.END) # Pulisce la lista vecchia
    
    percorso = os.path.expanduser("~")
    trovati = []

    # Il robot cerca Foto, PDF e Messaggi (file .txt o .log)
    for cartella, sottocartelle, files in os.walk(percorso):
        for nome in files:
            if cosa_cerchi in nome.lower():
                percorso_completo = os.path.join(cartella, nome)
                lista_risultati.insert(tk.END, percorso_completo)
                trovati.append(percorso_completo)
    
    if not trovati:
        messagebox.showinfo("Ops!", "Non ho trovato nulla con quel nome.")

def apri_file(event):
    # Quando clicchi due volte, il Mac apre il file!
    file_selezionato = lista_risultati.get(lista_risultati.curselection())
    subprocess.call(['open', file_selezionato])

# --- CREAZIONE FINESTRA ---
root = tk.Tk()
root.title("Il mio Super Detective 🕵️‍♂️")
root.geometry("500x400")

tk.Label(root, text="Cosa cerchi? (Foto, PDF, Messaggi)", font=("Arial", 12)).pack(pady=10)

voce_ricerca = tk.Entry(root, width=40)
voce_ricerca.pack(pady=5)

# --- BOTTONE COLORATO ---
bottone = tk.Button(root, text="AVVIA RICERCA 🚀", command=cerca_e_mostra, 
                   bg="blue", fg="white", font=("Arial", 10, "bold"))
bottone.pack(pady=20)

tk.Label(root, text="Risultati (Doppio clic per aprire):").pack()

lista_risultati = tk.Listbox(root, width=60, height=10)
lista_risultati.pack(pady=5)
lista_risultati.bind('<Double-1>', apri_file) # Collega il doppio clic all'apertura

root.mainloop()