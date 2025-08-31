To setup the UI in a new environment 

1. Firstly create a virtual environment in python followed by downloading psycopg2 and tk (already installed in python 3.8+).

python -m venv venv

.\venv\Scripts\Activate.ps1 --Powershell

.\venv\Scripts\activate.bat -CMD Windows

source venv/bin/activate -Mac/Linux


2. Run the RunAllSQLFiles.sql in pg ensuring that you take note of the username and password along with established port.

3. In the top section of the code modify the DB parameter with your own db information.

DB = {
    'dbname': 'Team[15]DB',
    'user': 'postgres',
    'password': 'superuser',
    'host': 'localhost',
    'port': '5432'
}

4. Lastly, run the script python Team15-U05939898.py 