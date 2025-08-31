import psycopg2
import tkinter as tk
from tkinter import ttk, messagebox

#=== PostgreSQL Connection Settings ===
DB = {
    'dbname': 'Team[15]DB',
    'user': 'postgres',
    'password': 'superuser',
    'host': 'localhost',
    'port': '5432'
}

#Connect to database using psycopg2 library
def condb():
    try:
        return psycopg2.connect(**DB)  #make the connection to the db
    except Exception as exc:  #if there is an error
        messagebox.showerror("Error", str(exc))  #print the error otherwise
        return None  #return nothing

#Helper function to show a toast popup
def toast_message(root, msg):
    popup = tk.Toplevel(root) #popup sits at the top level above all other frames
    popup.overrideredirect(True)  #remove window border
    popup.attributes("-topmost", True)  #keep on top most attribute
    popup.geometry(f"250x50+{root.winfo_rootx() + 100}+{root.winfo_rooty() + 100}")  #near main window set the geometry of the popup to be 250x50 and for it to sit in the window root
    ttk.Label(popup, text=msg, padding=10, anchor='center').pack(expand=True, fill='both') #Set the popup as a label with the text shown as the message parsed along with padding 
    popup.after(1500, popup.destroy)  #Auto-close after 1.5 seconds

#Helper functions to help for insert
def prep_insert(entries, tf):
    columns = ', '.join(tf)  #columns are joined by the table field with a ,
    placeholders = ', '.join(['%s'] * len(tf))  #Create place holder strings for insertion
    d = [entries[field].get() for field in tf]  #obtain the data list
    return columns, placeholders, d  #return the columns, placeholder string and the data

##Helper function for update
def prep_update(entries, tf, id_field):
    field_value_pairs = [
        (field, entries[field].get())
        for field in tf
        if field != id_field and entries[field].get()  #Only if not empty, obtain the fields from the given entry for the fields in table fields once the field is not equal to the field_id (to avoid overwriting )
    ]
    set_clause = ', '.join(f"{field}=%s" for field, _ in field_value_pairs)  #Create SET clause dynamically as to not overwrite other data
    d = [value for _, value in field_value_pairs]  #List of non-empty field values as to not create empty columns
    d.append(entries[id_field].get())  #Append the identifier value at the end
    return set_clause, d #return the clause and associated data


#Helper function for deleting row
def prep_delete(entries, id_field):
    return entries[id_field].get()  #return id_fields for entries and returns the ID field

#Formatting helper function
def format_label(fn):
    return fn.replace('_', ' ').title()  #Gets rid of the underscore and formats nicely

def CAF(ft, ttn, tf, id_field, root_window):  #Create action frame
    entries = {}  #Dictionary to hold all the entry widgets for each table
    ff = ttk.Frame(ft, padding=(10, 10))  #Form frame for filling out the input box in the frame tab and set the padding for the frame to be 10 pixels by 10 pixels
    ff.grid(row=0, column=0, sticky="nsew")  #Initialize the grid for the form frame and place the form frame within the grid
    bf = ttk.Frame(ft, padding=(10, 10))  #Initialize the button frame with padding for the grid
    bf.grid(row=0, column=1, sticky="nsew")  #apply the grid and stretch it across the frame

    for i, field in enumerate(tf):  #for each index for a given field
        ttk.Label(ff, text=format_label(field)).grid(row=i, column=0, sticky='w', pady=2)  #Create a label within the frame and set the row label to be in the first column with the text alignment to the left with padding
        e_w = ttk.Entry(ff)  #Create entry widget within the frame field for user input
        e_w.grid(row=i, column=1, pady=2)  #Place a grid within the widget space along with padding
        entries[field] = e_w  #Set the entry for the given field to be the input from the input box

    def clear_form():  #Clear the form of the previous input
        for entry in entries.values():  #For each entry widget within the saved entries
            entry.delete(0, tk.END)  #Delete the input for that widget (clearing input boxes)

    def insert():  #Insert function
        if any(not entries[field].get() for field in tf):  #Validation check ensuring that no field is left empty for a given insertion for a table
            messagebox.showerror("Error", "All fields must be filled out.")  #If the field is empty prompt error and return function
            return
        columns, placeholders, d = prep_insert(entries, tf)  #Set the columns, placeholder strings and the data from the helper function
        connection = condb()  #Make the database connection
        if connection:  #if the connection is made
            try:
                db_cursor = connection.cursor()  #initialize cursor for established connection and set it as the db_cursor
                db_cursor.execute(f"INSERT INTO {ttn} ({columns}) VALUES ({placeholders})", d)  #execute sql query
                connection.commit()  #commit the changes to the database
                toast_message(root_window, f"Inserted into {ttn}.")  #display popup
                db_cursor.close()  #Close the db cursor
                clear_form()  #clear the form of user inputs after insertion
            except Exception as exc:  #If an error occurs prompt the user with the insertion error
                messagebox.showerror("Error", str(exc))
            finally:
                connection.close()

    def update():  #Update function
        row_id = entries[id_field].get()  #Obtain the target row from the entry widget into the id_field
        if not row_id:  #If the row was not identified
            messagebox.showerror("Error", f"{id_field} is needed to update the target row.")
            return
        set_clause, d = prep_update(entries, tf, id_field)  #Using the helper function make the set clause and the data for the update
        connection = condb()  #Establish connection to db
        if connection:  #Once the connection is successful
            try:
                db_cursor = connection.cursor()
                db_cursor.execute(f"UPDATE {ttn} SET {set_clause} WHERE {id_field} = %s", d)  #Make the update
                connection.commit()  #Commit the update to the db
                toast_message(root_window, f"Updated {ttn}.")  #display popup
                db_cursor.close() #close the connection
                clear_form() #wipe the inputs
            except Exception as exc: #If there is an error with the execution
                messagebox.showerror("Error", str(exc)) #Show the error as window
            finally: #close the connection
                connection.close()

    def delete():  #Delete function
        row_id = prep_delete(entries, id_field) #obtain the id_field for the row id 
        if not row_id: #if the id_field does not indicate the row id
            messagebox.showerror("Error", f"{id_field} is needed to delete.") #prompt window to display the error
            return #return
        if not messagebox.askyesno("Confirm Delete", f"Are you sure you want to delete record {row_id}?"): #as yes or no box for deleting row
            return #if no return but do not wipe input
        connection = condb() #establish db connection
        if connection: #If the conneciton is 
            try:
                db_cursor = connection.cursor()
                db_cursor.execute(f"DELETE FROM {ttn} WHERE {id_field} = %s", (row_id,)) #perform row delte from table name where the id_field 
                connection.commit() #commit changes to the db
                toast_message(root_window, f"Deleted from {ttn}.")  #display popup
                db_cursor.close()
                clear_form()
            except Exception as exc:
                messagebox.showerror("Error", str(exc))
            finally:
                connection.close()

    def view_table():  #View table contents, used to view the entire table for each of the update/insert/delete pages
        view_window = tk.Toplevel() #set view window to be at the front most view
        view_window.title(f"View {ttn}") #View for table name 
        view_window.geometry("800x400")

        tree = ttk.Treeview(view_window) #indicate the viewing window
        tree.pack(expand=True, fill="both", side="left") #expand to fit all rows and orient the text left
        scrollbar = ttk.Scrollbar(view_window, orient="vertical", command=tree.yview) #delcare the scroll bar on the righ
        scrollbar.pack(side="right", fill="y") #pack the scroll bar on the right and fill
        tree.configure(yscroll=scrollbar.set) #configure the tree to move with the scroll bar to view the rest of the rows
        #export to csv for all tables
        def export_to_csv():
            import csv
            file_path = f"{ttn}_export.csv"
            with open(file_path, mode='w', newline='') as file:
                writer = csv.writer(file)
                writer.writerow(tree['columns'])
                for child in tree.get_children():
                    writer.writerow(tree.item(child)['values'])
            toast_message(root_window, f"{ttn} exported successfully.")  #display popup
        #assign export function to button view
        ttk.Button(view_window, text="Export to CSV", command=export_to_csv).pack(pady=5)
        #Repeated steps for the connection to the db
        connection = condb()
        if connection:
            try:
                db_cursor = connection.cursor()
                db_cursor.execute(f"SELECT * FROM {ttn} LIMIT 100") #selection query to select all rows from the table name
                rows = db_cursor.fetchall() #fetch all the rows
                colnames = [desc[0] for desc in db_cursor.description] #in the first row of the column indicate the column description
                tree['columns'] = colnames #Columns set as column names
                tree['show'] = 'headings' 
                #geometry setup for the column names and column rows
                for col in colnames:
                    tree.heading(col, text=col)
                    tree.column(col, anchor='center')
                for i, row in enumerate(rows):
                    tree.insert('', 'end', values=row, tags=('oddrow' if i % 2 else 'evenrow'))
                tree.tag_configure('oddrow', background='lightgray')
                tree.tag_configure('evenrow', background='white')
                db_cursor.close() #close the cursor for the db
            except Exception as e:
                messagebox.showerror("Error", str(e))
            finally:
                connection.close() #sever connection

    ttk.Button(bf, text=f"Insert into {ttn}", command=insert).pack(pady=5, fill='x') #insert button
    ttk.Button(bf, text=f"Update {ttn}", command=update).pack(pady=5, fill='x') #update button
    ttk.Button(bf, text=f"Delete from {ttn}", command=delete).pack(pady=5, fill='x') #Delete from button
    ttk.Button(bf, text=f"Select {ttn} contents", command=view_table).pack(pady=5, fill='x') #Select to view table content

def CMW():  #Create Main Window (no parameters needed)
    rt = tk.Tk()  #Create the main app window
    rt.title("Database Manager")  #Set the title of the main 
    rt.geometry("800x600")  #set the size of window
    style = ttk.Style()  #create a style object for the look and feel
    style.theme_use('clam')  #apply the generic theme
    nt = ttk.Notebook(rt)  #create a notebook widget for interface
    nt.pack(expand=True, fill="both")  #expand the notebook to fill the window

    #create Frames for each tab
    cust = ttk.Frame(nt)  #Customers frame
    rest = ttk.Frame(nt)  #Restaurants frame
    order = ttk.Frame(nt)  # Orders frame
    summ = ttk.Frame(nt)  #Order Summary frame
    select = ttk.Frame(nt)  #Select Data frame

    #add frames as separate tabs to the notebook
    nt.add(cust, text="Customers")  #add Customers tab
    nt.add(rest, text="Restaurants")  #Add Restaurants tab
    nt.add(order, text="Orders")  # add Orders tab
    nt.add(summ, text="View Orders Summary")  #add Order Summary tab
    nt.add(select, text="Select Data")  #add Select tab

  
    #PCreate action frame, frame used to interact with each screen and their field parameters
    CAF(cust, "customers", ["first_name", "last_name", "email", "phone", "address", "dob"], id_field="email", root_window=rt)
    CAF(rest, "restaurants", ["name", "cuisine", "address", "market_id"], id_field="restaurant_id", root_window=rt)
    CAF(order, "orders", ["customer_id", "restaurant_id", "driver_id", "payment_id", "points_applied"], id_field="order_id", root_window=rt)

    def view_customer_order_summary():  #function to view the Customer Order Summary screen
        view_window = tk.Toplevel()  #create a new popup window
        view_window.title("Customer Order Summary")  #set popup window title
        view_window.geometry("800x400")  #set popup size

        tree = ttk.Treeview(view_window)  #create Treeview widget for showing data
        tree.pack(expand=True, fill="both", side="left")  #expand tree in window
        scrollbar = ttk.Scrollbar(view_window, orient="vertical", command=tree.yview)  #create scrollbar
        scrollbar.pack(side="right", fill="y")  #Attach scrollbar to right side
        tree.configure(yscroll=scrollbar.set)  #link scrollbar to Treeview

        def export_summary_to_csv():  #function to export CSV
            import csv  #import CSV module
            file_path = "customer_order_summary_export.csv"  #set file path
            with open(file_path, mode='w', newline='') as file: 
                writer = csv.writer(file)  
                writer.writerow(tree['columns'])  
                for child in tree.get_children():
                    writer.writerow(tree.item(child)['values'])  
            toast_message(rt, "CSV Export Successful.")  

        ttk.Button(view_window, text="Export to CSV", command=export_summary_to_csv).pack(pady=5)  #export csv button

        connection = condb()  #establish connection to database
        if connection:
            try:
                db_cursor = connection.cursor()  #create database cursor
                db_cursor.execute("SELECT * FROM customer_order_summary")  #fetch all summary records
                rows = db_cursor.fetchall()  #get all fetched data
                colnames = [desc[0] for desc in db_cursor.description]  #extract column names
                tree['columns'] = colnames  #set column headers
                tree['show'] = 'headings'  #remove default first empty column
                for col in colnames:
                    tree.heading(col, text=col)  #set each heading text
                    tree.column(col, anchor='center')  #center-align each column
                for i, row in enumerate(rows):
                    tree.insert('', 'end', values=row, tags=('oddrow' if i % 2 else 'evenrow'))  #insert rows
                tree.tag_configure('oddrow', background='lightgray')  #alternate odd row color
                tree.tag_configure('evenrow', background='white')  #alternate even row color
                db_cursor.close()  #close cursor after use
            except Exception as exc:
                messagebox.showerror("Error", str(exc))  
            finally:
                connection.close()  

    ttk.Button(summ, text="View Customer Order Summary", command=view_customer_order_summary).pack(pady=10)  #button to view summary window

    tables = [  #List of tables
        "customers", "markets", "restaurants", "employees",
        "payments", "orders", "items", "reviews",
        "support_tickets", "vehicles", "ordered_items"
    ]

    table_choice = tk.StringVar()  #String var to hold table choice 
    table_dropdown = ttk.Combobox(select, textvariable=table_choice, values=tables, state="readonly")  #create dropdown for table selection ensuring it is read only for the best security practices and to avoid an over-write
    table_dropdown.pack(pady=10)  #Embed dropdown menu with padding

    def view_selected_table():  #Function to view the selected table
        selected_table = table_choice.get()  #Get table name
        if not selected_table:
            messagebox.showerror("Error", "No Table.")  
            return

        view_window = tk.Toplevel()  #create popup window to view selected table
        view_window.title(f"View {selected_table}")  #set popup title
        view_window.geometry("900x500")  #set popup window size

        tree = ttk.Treeview(view_window)  #treeview to display table data
        tree.pack(expand=True, fill="both", side="left")  #Expand view
        scrollbar = ttk.Scrollbar(view_window, orient="vertical", command=tree.yview)  #Embed scrollbar
        scrollbar.pack(side="right", fill="y")  #attach scrollbar
        tree.configure(yscroll=scrollbar.set)  #link scrollbar

        def load_table_data():  #only reloads table data
            connection = condb()  #Connect to database
            if connection:
                try:
                    db_cursor = connection.cursor()  #create cursor
                    db_cursor.execute(f"SELECT * FROM {selected_table} LIMIT 100")  #Query table
                    rows = db_cursor.fetchall()  #fetch records
                    colnames = [desc[0] for desc in db_cursor.description]  # extract columns

                    tree.delete(*tree.get_children())  #clear old records, specifically ones stored in the tree but not in the db
                    tree['columns'] = colnames  #set new columns 
                    tree['show'] = 'headings'  #Only show headings

                    for col in colnames:
                        tree.heading(col, text=col)  #set column heading
                        tree.column(col, width=150, anchor='center')  #fixed column width and centered text

                    for i, row in enumerate(rows):
                        tree.insert('', 'end', values=row, tags=('oddrow' if i % 2 else 'evenrow'))  #insert rows

                    tree.tag_configure('oddrow', background='lightgray')  #Style for odd
                    tree.tag_configure('evenrow', background='white')  #Style for even

                    view_window.title(f"View {selected_table} ({len(rows)} rows)")  #update table view

                    db_cursor.close()  
                except Exception as e:
                    messagebox.showerror("Error", str(e))  
                finally:
                    connection.close()  

        ttk.Button(view_window, text="Refresh Table", command=load_table_data).pack(pady=5)  #intialize refresh button 
        load_table_data()  #load data upon refrsh

    ttk.Button(select, text="View Table", command=view_selected_table).pack(pady=5)  #button for table view

    rt.mainloop()  #start main loop from root

CMW()
