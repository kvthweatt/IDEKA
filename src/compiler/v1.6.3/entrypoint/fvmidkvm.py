from pathlib import Path

def main():
    cwd = Path.cwd()
    old_str = "compiler.fvm."
    new_str = "compiler.idkvm."
    
    # Iterate over both .idk and .py extensions
    for ext in ("*.idk", "*.py"):
        for filepath in cwd.rglob(ext):
            if not filepath.is_file():
                continue
                
            try:
                # Read file as UTF-8 text
                text = filepath.read_text(encoding="utf-8")
                
                # Only write back if the substring is actually found
                if old_str in text:
                    new_text = text.replace(old_str, new_str)
                    filepath.write_text(new_text, encoding="utf-8")
                    print(f"Modified: {filepath.relative_to(cwd)}")
                    
            except UnicodeDecodeError:
                print(f"Skipped (encoding error): {filepath.relative_to(cwd)}")
            except Exception as e:
                print(f"Error processing {filepath.relative_to(cwd)}: {e}")

if __name__ == "__main__":
    main()