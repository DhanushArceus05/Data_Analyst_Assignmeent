def convert_time(total_minutes):
    if total_minutes < 0:
        return "Invalid input"
    hours = total_minutes // 60
    minutes = total_minutes % 60
    hr_label = "hr" if hours == 1 else "hrs"
    return f"{hours} {hr_label} {minutes} minutes"

if __name__ == "__main__":
    print(convert_time(130))
    print(convert_time(110))
