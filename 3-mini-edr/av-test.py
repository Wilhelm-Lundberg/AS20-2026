import platform
system = platform.system()

if system == "Windows":
    # Fortsätt med specifik kod
    print("Windows upptäckt. Scriptet fortsätter...")

elif system == "Linux":
    print("Linux upptäckt. Detta script är avsett för Windows.")
    exit()

elif system == "Darwin":
    print("MacOS upptäckt. Detta script är avsett för Windows.")
    exit()

else:
    print("Okänt operativsystem ({system}). Detta script är avsett för Windows. Avbryter körning.")

