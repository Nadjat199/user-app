
import { useEffect, useState } from "react";

const API_URL = import.meta.env.VITE_API_URL || "";

function App() {
  const [users, setUsers] = useState([]);
  const [name, setName] = useState("");
  const [email, setEmail] = useState("");
  const [error, setError] = useState("");
  const [loading, setLoading] = useState(false);

  // Charger les utilisateurs
  const loadUsers = async () => {
    try {
      const response = await fetch(`${API_URL}/api/users`);

      if (!response.ok) {
        throw new Error("Impossible de charger les utilisateurs.");
      }

      const data = await response.json();
      setUsers(data);
      setError("");
    } catch (err) {
      setError(err.message);
    }
  };

  useEffect(() => {
    loadUsers();
  }, []);

  // Ajouter un utilisateur
  const createUser = async (event) => {
    event.preventDefault();

    setLoading(true);
    setError("");

    try {
      const response = await fetch(`${API_URL}/api/users`, {
        method: "POST",
        headers: {
          "Content-Type": "application/json",
        },
        body: JSON.stringify({
          name: name.trim(),
          email: email.trim(),
        }),
      });

      if (!response.ok) {
        throw new Error("Erreur lors de l'ajout de l'utilisateur.");
      }

      setName("");
      setEmail("");

      await loadUsers();
    } catch (err) {
      setError(err.message);
    } finally {
      setLoading(false);
    }
  };

  // Supprimer un utilisateur
  const deleteUser = async (id) => {
    if (
      !window.confirm(
        "Voulez-vous vraiment supprimer cet utilisateur ?"
      )
    ) {
      return;
    }

    try {
      const response = await fetch(`${API_URL}/api/users/${id}`, {
        method: "DELETE",
      });

      if (!response.ok) {
        throw new Error("Erreur lors de la suppression.");
      }

      await loadUsers();
    } catch (err) {
      setError(err.message);
    }
  };

  return (
    <div className="container">

      {/* En-tête */}
      <header className="header">
        <div className="logo">UH</div>

        <h1>UserHub</h1>

        <p>Plateforme de gestion des utilisateurs</p>

        <span className="technology">
          React + Spring Boot + PostgreSQL
        </span>
      </header>

      {/* Message d'erreur */}
      {error && (
        <div className="error">
          {error}
        </div>
      )}

      {/* Formulaire d'ajout */}
      <section className="card">
        <div className="section-title">
          <h2>Ajouter un utilisateur</h2>
          <p>
            Renseignez les informations du nouvel utilisateur.
          </p>
        </div>

        <form onSubmit={createUser}>

          <div className="form-group">
            <label htmlFor="name">Nom complet</label>

            <input
              id="name"
              type="text"
              placeholder="Exemple : Jean Dupont"
              value={name}
              onChange={(e) => setName(e.target.value)}
              required
            />
          </div>

          <div className="form-group">
            <label htmlFor="email">Adresse e-mail</label>

            <input
              id="email"
              type="email"
              placeholder="Exemple : jean@gmail.com"
              value={email}
              onChange={(e) => setEmail(e.target.value)}
              required
            />
          </div>

          <button type="submit" disabled={loading}>
            {loading
              ? "Ajout en cours..."
              : "+ Ajouter l'utilisateur"}
          </button>

        </form>
      </section>

      {/* Liste des utilisateurs */}
      <section className="card">

        <div className="section-title users-heading">
          <div>
            <h2>Liste des utilisateurs</h2>
            <p>
              Consultez et gérez les utilisateurs enregistrés.
            </p>
          </div>

          <span className="user-count">
            {users.length} utilisateur(s)
          </span>
        </div>

        {users.length === 0 ? (
          <div className="empty">
            <p>
              Aucun utilisateur enregistré pour le moment.
            </p>
          </div>
        ) : (

          <div className="users-list">

            {users.map((user) => (
              <div className="user" key={user.id}>

                <div className="user-avatar">
                  {(user.name || "?")
                    .charAt(0)
                    .toUpperCase()}
                </div>

                <div className="user-info">

                  <div className="user-name">
                    {user.name || "Nom non renseigné"}
                  </div>

                  <div className="user-email">
                    <span>Adresse e-mail</span>
                    {user.email}
                  </div>

                </div>

                <button
                  className="delete-button"
                  onClick={() => deleteUser(user.id)}
                  type="button"
                >
                  Supprimer
                </button>

              </div>
            ))}

          </div>
        )}

      </section>

      {/* Pied de page */}
      <footer>
        © 2026 UserHub - Gestion des utilisateurs
      </footer>

    </div>
  );
}

export default App;